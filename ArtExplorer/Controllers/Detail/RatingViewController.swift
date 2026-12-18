//
//  RatingViewController.swift
//  ArtExplorer
//

import UIKit

// Modal screen where the user gives 1-5 stars and writes a short note.
// The result goes back to the detail screen with a closure (onSave).
class RatingViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var artworkTitleLabel: UILabel!
    @IBOutlet private weak var starsLabel: UILabel!
    @IBOutlet private weak var starsStepper: UIStepper!
    @IBOutlet private weak var noteTextField: UITextField!

    // MARK: - Properties

    var artworkTitle = ""
    var currentRating: ArtworkRating?
    var onSave: ((ArtworkRating) -> Void)?

    private let maxNoteLength = 100

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        noteTextField.delegate = self
        artworkTitleLabel.text = artworkTitle

        if let rating = currentRating {
            starsStepper.value = Double(rating.stars)
            noteTextField.text = rating.note
        }
        updateStarsLabel()
    }

    // MARK: - Actions

    @IBAction private func starsChanged(_ sender: UIStepper) {
        updateStarsLabel()
    }

    @IBAction private func saveTapped(_ sender: UIButton) {
        let note = noteTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard note.count <= maxNoteLength else {
            showAlert(title: "Note is too long", message: "Please write up to \(maxNoteLength) characters.")
            return
        }

        let rating = ArtworkRating(stars: Int(starsStepper.value), note: note)
        onSave?(rating)
        dismiss(animated: true)
    }

    @IBAction private func cancelTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }

    // MARK: - Helpers

    private func updateStarsLabel() {
        starsLabel.text = ArtworkRating.starsText(for: Int(starsStepper.value))
    }
}

// MARK: - UITextFieldDelegate

extension RatingViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
