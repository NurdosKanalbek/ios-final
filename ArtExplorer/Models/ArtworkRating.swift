//
//  ArtworkRating.swift
//  ArtExplorer
//

import Foundation

// User's own rating for an artwork (made on the Rating screen)
struct ArtworkRating: Codable {
    let stars: Int  // 1...5
    let note: String

    static let maxStars = 5

    var starsText: String {
        return ArtworkRating.starsText(for: stars)
    }

    // "★★★☆☆" for 3. Used on the detail screen, rating screen and favorites cell
    static func starsText(for count: Int) -> String {
        let filled = String(repeating: "★", count: count)
        let empty = String(repeating: "☆", count: max(0, maxStars - count))
        return filled + empty
    }
}
