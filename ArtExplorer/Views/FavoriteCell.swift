//
//  FavoriteCell.swift
//  ArtExplorer
//

import UIKit

class FavoriteCell: UITableViewCell {

    // MARK: - Outlets

    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var ratingLabel: UILabel!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        artworkImageView.layer.cornerRadius = 6
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        artworkImageView.cancelArtworkImage()
        artworkImageView.image = nil
    }

    // MARK: - Configure

    func configure(with artwork: Artwork, rating: ArtworkRating?) {
        titleLabel.text = artwork.displayTitle
        ratingLabel.text = rating?.starsText ?? "Not rated yet"
        artworkImageView.setArtworkImage(from: artwork.thumbnailURL)
    }
}

// MARK: - ReusableCell

extension FavoriteCell: ReusableCell {}
