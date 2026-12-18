//
//  UIImageView+Artwork.swift
//  ArtExplorer
//

import UIKit
import Kingfisher

// Cells and the detail screen load pictures the same way,
// so the Kingfisher code is only here.
extension UIImageView {

    func setArtworkImage(from url: URL?) {
        let placeholder = UIImage(systemName: "photo")

        guard let url = url else {
            // some artworks don't have an image at all
            image = placeholder
            return
        }

        kf.indicatorType = .activity
        kf.setImage(with: url, placeholder: placeholder, options: [.transition(.fade(0.25))])
    }

    func cancelArtworkImage() {
        kf.cancelDownloadTask()
    }
}
