//
//  ArtworksResponse.swift
//  ArtExplorer
//

import Foundation

// Whole JSON that /artworks and /artworks/search return.
// We only decode the parts we use.
struct ArtworksResponse: Codable {
    let pagination: Pagination
    let data: [Artwork]
}

struct Pagination: Codable {
    let total: Int
    let currentPage: Int
    let totalPages: Int

    enum CodingKeys: String, CodingKey {
        case total
        case currentPage = "current_page"
        case totalPages = "total_pages"
    }
}
