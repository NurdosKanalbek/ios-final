//
//  ArtworkDetailViewController.swift
//  ArtExplorer
//

import UIKit

class ArtworkDetailViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var artistLabel: UILabel!
    @IBOutlet private weak var dateLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var ratingLabel: UILabel!
    @IBOutlet private weak var infoLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!

    // MARK: - Properties

    var artwork: Artwork? // the previous screen sets it in prepare(for:sender:)
    private let store = FavoritesStore.shared

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        showArtwork()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // favorite can be removed on the Favorites tab, so update every time
        updateFavoriteButton()
        updateRatingLabel()
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "showRating",
              let ratingVC = segue.destination as? RatingViewController,
              let artwork = artwork else { return }

        // data forward
        ratingVC.artworkTitle = artwork.displayTitle
        ratingVC.currentRating = store.rating(for: artwork.id)

        // data back: Rating screen calls this closure when the user taps Save
        ratingVC.onSave = { [weak self] rating in
            self?.store.setRating(rating, for: artwork.id)
            self?.updateRatingLabel()
        }
    }

    // MARK: - Actions

    @IBAction private func favoriteTapped(_ sender: UIButton) {
        guard let artwork = artwork else { return }
        store.toggleFavorite(artwork)
        updateFavoriteButton()
    }

    // MARK: - UI

    private func showArtwork() {
        guard let artwork = artwork else {
            titleLabel.text = "Artwork not found"
            return
        }

        titleLabel.text = artwork.displayTitle
        artistLabel.text = artwork.artistDisplay ?? "Unknown artist"
        dateLabel.text = artwork.dateDisplay ?? "Date unknown"
        infoLabel.text = makeInfoText(for: artwork)

        let description = artwork.descriptionHTML?.withoutHTMLTags ?? ""
        descriptionLabel.text = description.isEmpty ? "There is no description for this artwork." : description

        artworkImageView.setArtworkImage(from: artwork.fullImageURL)
    }

    private func makeInfoText(for artwork: Artwork) -> String {
        let rows: [(name: String, value: String?)] = [
            ("Medium", artwork.mediumDisplay),
            ("Dimensions", artwork.dimensions),
            ("Place", artwork.placeOfOrigin),
            ("Department", artwork.departmentTitle),
            ("Credit", artwork.creditLine)
        ]

        var lines: [String] = []
        for row in rows {
            if let value = row.value, !value.isEmpty {
                lines.append("\(row.name): \(value)")
            }
        }

        return lines.isEmpty ? "No extra information." : lines.joined(separator: "\n")
    }

    private func updateFavoriteButton() {
        guard let artwork = artwork else { return }
        let isFavorite = store.isFavorite(artwork)
        favoriteButton.configuration?.title = isFavorite ? "Saved" : "Favorite"
        favoriteButton.configuration?.image = UIImage(systemName: isFavorite ? "heart.fill" : "heart")
    }

    private func updateRatingLabel() {
        guard let artwork = artwork, let rating = store.rating(for: artwork.id) else {
            ratingLabel.text = "You haven't rated this artwork yet."
            return
        }

        if rating.note.isEmpty {
            ratingLabel.text = "Your rating: \(rating.starsText)"
        } else {
            ratingLabel.text = "Your rating: \(rating.starsText)\n\"\(rating.note)\""
        }
    }
}
