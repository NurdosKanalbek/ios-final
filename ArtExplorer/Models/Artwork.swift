//
//  Artwork.swift
//  ArtExplorer
//

import Foundation

// One artwork from the Art Institute of Chicago API.
// It is a struct because it is just data: we don't need identity or inheritance here.
struct Artwork: Codable {
    let id: Int
    let title: String?
    let artistDisplay: String?
    let dateDisplay: String?
    let dateEnd: Int?
    let mediumDisplay: String?
    let dimensions: String?
    let placeOfOrigin: String?
    let departmentTitle: String?
    let creditLine: String?
    let descriptionHTML: String?
    let imageId: String?
    let isPublicDomain: Bool?

    // API uses snake_case names, so we map them to our Swift names
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case artistDisplay = "artist_display"
        case dateDisplay = "date_display"
        case dateEnd = "date_end"
        case mediumDisplay = "medium_display"
        case dimensions
        case placeOfOrigin = "place_of_origin"
        case departmentTitle = "department_title"
        case creditLine = "credit_line"
        case descriptionHTML = "description"
        case imageId = "image_id"
        case isPublicDomain = "is_public_domain"
    }

    // MARK: - Computed properties

    var displayTitle: String {
        guard let title = title, !title.isEmpty else {
            return "Untitled"
        }
        return title
    }

    // artist_display looks like "Vincent van Gogh\nDutch, 1853–1890",
    // in the list we only need the first line with the name
    var artistName: String {
        guard let artistDisplay = artistDisplay, !artistDisplay.isEmpty else {
            return "Unknown artist"
        }
        return artistDisplay.components(separatedBy: "\n").first ?? artistDisplay
    }

    var thumbnailURL: URL? {
        return imageURL(width: 200)
    }

    var fullImageURL: URL? {
        return imageURL(width: 843) // 843 is the size AIC recommends (it is cached on their side)
    }

    // MARK: - Private

    // Images come from the IIIF server: {base}/{image_id}/full/{width},/0/default.jpg
    private func imageURL(width: Int) -> URL? {
        guard let imageId = imageId else {
            return nil
        }
        return URL(string: "\(APIConstants.imageBaseURL)/\(imageId)/full/\(width),/0/default.jpg")
    }
}
