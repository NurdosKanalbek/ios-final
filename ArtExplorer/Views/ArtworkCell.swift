//
//  ArtworkCell.swift
//  ArtExplorer
//

import UIKit

class ArtworkCell: UITableViewCell {

    // MARK: - Outlets

    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var artistLabel: UILabel!
    @IBOutlet private weak var dateLabel: UILabel!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        artworkImageView.layer.cornerRadius = 8
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        // stop the old download, otherwise the old picture can show up in a reused cell
        artworkImageView.cancelArtworkImage()
        artworkImageView.image = nil
        titleLabel.text = nil
        artistLabel.text = nil
        dateLabel.text = nil
    }

    // MARK: - Configure

    func configure(with artwork: Artwork) {
        titleLabel.text = artwork.displayTitle
        artistLabel.text = artwork.artistName
        dateLabel.text = artwork.dateDisplay ?? "Date unknown"
        artworkImageView.setArtworkImage(from: artwork.thumbnailURL)
    }
}

// MARK: - ReusableCell

extension ArtworkCell: ReusableCell {}
