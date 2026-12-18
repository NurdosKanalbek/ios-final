//
//  FavoritesViewController.swift
//  ArtExplorer
//

import UIKit

class FavoritesViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyStackView: UIStackView!
    @IBOutlet private weak var emptyImageView: UIImageView!

    // MARK: - Properties

    private let store = FavoritesStore.shared

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        emptyImageView.image = UIImage(systemName: "heart.slash")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // favorites could change on the detail screen, so we reload every time
        tableView.reloadData()
        updateEmptyState()
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "showDetail",
              let detailVC = segue.destination as? ArtworkDetailViewController,
              let cell = sender as? UITableViewCell,
              let indexPath = tableView.indexPath(for: cell) else { return }

        detailVC.artwork = store.favorites[indexPath.row]
    }

    // MARK: - UI

    private func updateEmptyState() {
        let isEmpty = store.favorites.isEmpty
        emptyStackView.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }
}

// MARK: - UITableViewDataSource

extension FavoritesViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return store.favorites.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: FavoriteCell.reuseIdentifier, for: indexPath) as! FavoriteCell
        let artwork = store.favorites[indexPath.row]
        cell.configure(with: artwork, rating: store.rating(for: artwork.id))
        return cell
    }

    // swipe to delete
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        store.removeFavorite(at: indexPath.row)
        tableView.deleteRows(at: [indexPath], with: .automatic)
        updateEmptyState()
    }
}

// MARK: - UITableViewDelegate

extension FavoritesViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
