//
//  FilterViewController.swift
//  ArtExplorer
//

import UIKit

// MARK: - Delegate

// List screen implements this to get the new filter back
protocol FilterViewControllerDelegate: AnyObject {
    func filterViewController(_ controller: FilterViewController, didApply filter: ArtworkFilter)
}

class FilterViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var searchTextField: UITextField!
    @IBOutlet private weak var sortSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var publicDomainSwitch: UISwitch!

    // MARK: - Properties

    weak var delegate: FilterViewControllerDelegate? // weak, so we don't get a retain cycle
    var currentFilter = ArtworkFilter() // list screen passes its filter here before showing us

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        searchTextField.delegate = self
        fillForm(with: currentFilter)
    }

    // MARK: - Actions

    @IBAction private func applyTapped(_ sender: UIButton) {
        let newFilter = readFilterFromForm()
        delegate?.filterViewController(self, didApply: newFilter)
        dismiss(animated: true)
    }

    @IBAction private func resetTapped(_ sender: UIButton) {
        fillForm(with: ArtworkFilter())
    }

    // MARK: - Helpers

    private func fillForm(with filter: ArtworkFilter) {
        searchTextField.text = filter.searchText
        sortSegmentedControl.selectedSegmentIndex = filter.sortOrder.rawValue
        publicDomainSwitch.isOn = filter.onlyPublicDomain
    }

    private func readFilterFromForm() -> ArtworkFilter {
        var filter = ArtworkFilter()
        filter.searchText = searchTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        filter.sortOrder = SortOrder(rawValue: sortSegmentedControl.selectedSegmentIndex) ?? .relevance
        filter.onlyPublicDomain = publicDomainSwitch.isOn
        return filter
    }
}

// MARK: - UITextFieldDelegate

extension FilterViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder() // hide keyboard on "Search"
        return true
    }
}
