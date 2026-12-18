//
//  ArtworksViewController.swift
//  ArtExplorer
//

import UIKit

class ArtworksViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var loadingIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var messageStackView: UIStackView!
    @IBOutlet private weak var messageImageView: UIImageView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - Properties

    private let service = ArtworkService()

    private var loadedArtworks: [Artwork] = []  // everything we got from the API
    private var visibleArtworks: [Artwork] = [] // after sort and filter, the table shows these
    private var filter = ArtworkFilter()

    private var currentPage = 1
    private var totalPages = 1
    private var isLoading = false
    private var currentTask: URLSessionDataTask?

    private var state: ViewState = .loading {
        didSet {
            updateUI()
        }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupRefreshControl()
        loadFirstPage()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let selectedIndexPath = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selectedIndexPath, animated: true)
        }
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard let identifier = segue.identifier else { return }

        switch identifier {
        case "showDetail":
            guard let detailVC = segue.destination as? ArtworkDetailViewController,
                  let cell = sender as? UITableViewCell,
                  let indexPath = tableView.indexPath(for: cell) else { return }
            detailVC.artwork = visibleArtworks[indexPath.row]
        case "showFilter":
            guard let filterVC = segue.destination as? FilterViewController else { return }
            filterVC.currentFilter = filter
            filterVC.delegate = self
        default:
            break
        }
    }

    // MARK: - Actions

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadFirstPage()
    }

    @objc private func didPullToRefresh() {
        loadFirstPage()
    }

    // MARK: - Loading data

    private func setupRefreshControl() {
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    private func loadFirstPage() {
        // cancel the old request, for example when the user changed the search text
        currentTask?.cancel()
        isLoading = false

        let isRefreshing = tableView.refreshControl?.isRefreshing ?? false
        if !isRefreshing {
            state = .loading
        }
        loadPage(1)
    }

    private func loadPage(_ page: Int) {
        guard !isLoading else { return }
        isLoading = true

        currentTask = service.fetchArtworks(searchText: filter.searchText, page: page) { [weak self] result in
            guard let self = self else { return }

            // cancelled request is an old one, the new one is already running
            if case .failure(.cancelled) = result {
                return
            }

            self.isLoading = false
            self.tableView.refreshControl?.endRefreshing()

            switch result {
            case .success(let response):
                self.handleLoaded(response, page: page)
            case .failure(let error):
                self.handleError(error, page: page)
            }
        }
    }

    private func handleLoaded(_ response: ArtworksResponse, page: Int) {
        currentPage = response.pagination.currentPage
        totalPages = response.pagination.totalPages

        if page == 1 {
            loadedArtworks = response.data
        } else {
            loadedArtworks.append(contentsOf: response.data)
        }
        applyFilter()
    }

    private func handleError(_ error: NetworkError, page: Int) {
        if page == 1 {
            state = .error(error.message)
        } else {
            // the first pages are already on screen, so just show an alert
            showAlert(title: "Could not load more", message: error.message)
        }
    }

    private func applyFilter() {
        visibleArtworks = filter.apply(to: loadedArtworks)
        tableView.reloadData()

        if visibleArtworks.isEmpty {
            state = .empty("No artworks found.\nTry another search or change the filter.")
        } else {
            state = .loaded
        }
    }

    // MARK: - UI

    private func updateUI() {
        switch state {
        case .loading:
            loadingIndicator.startAnimating()
            messageStackView.isHidden = true
            tableView.isHidden = true
        case .loaded:
            loadingIndicator.stopAnimating()
            messageStackView.isHidden = true
            tableView.isHidden = false
        case .empty(let text):
            showMessage(text, imageName: "magnifyingglass", showRetry: false)
        case .error(let text):
            showMessage(text, imageName: "wifi.exclamationmark", showRetry: true)
        }
    }

    private func showMessage(_ text: String, imageName: String, showRetry: Bool) {
        loadingIndicator.stopAnimating()
        tableView.isHidden = true
        messageStackView.isHidden = false
        messageLabel.text = text
        messageImageView.image = UIImage(systemName: imageName)
        retryButton.isHidden = !showRetry
    }

    private func updateFilterButton() {
        let imageName = filter.isDefault ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill"
        navigationItem.rightBarButtonItem?.image = UIImage(systemName: imageName)
        navigationItem.title = filter.searchText.isEmpty ? "Artworks" : "\"\(filter.searchText)\""
    }
}

// MARK: - UITableViewDataSource

extension ArtworksViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return visibleArtworks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // as! is ok here: the prototype cell in Main.storyboard has the ArtworkCell class
        let cell = tableView.dequeueReusableCell(withIdentifier: ArtworkCell.reuseIdentifier, for: indexPath) as! ArtworkCell
        cell.configure(with: visibleArtworks[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ArtworksViewController: UITableViewDelegate {

    // when the last cell is going to appear we load the next page
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let isLastRow = indexPath.row == visibleArtworks.count - 1
        if isLastRow && currentPage < totalPages && !isLoading {
            loadPage(currentPage + 1)
        }
    }
}

// MARK: - FilterViewControllerDelegate

extension ArtworksViewController: FilterViewControllerDelegate {

    func filterViewController(_ controller: FilterViewController, didApply newFilter: ArtworkFilter) {
        let searchChanged = newFilter.searchText != filter.searchText
        filter = newFilter
        updateFilterButton()

        if searchChanged || loadedArtworks.isEmpty {
            loadFirstPage() // new search text -> we need new data from the API
        } else {
            applyFilter() // only sort / switch changed -> use what we already have
        }
    }
}
