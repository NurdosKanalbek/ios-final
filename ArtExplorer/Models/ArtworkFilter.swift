//
//  ArtworkFilter.swift
//  ArtExplorer
//

import Foundation

// Raw values are the same as segment indexes in the Filter screen
enum SortOrder: Int {
    case relevance = 0
    case titleAZ = 1
    case newest = 2
    case oldest = 3
}

// Settings from the Filter screen. Filter screen creates it and sends it back to the list.
struct ArtworkFilter {
    var searchText = ""
    var sortOrder: SortOrder = .relevance
    var onlyPublicDomain = false

    var isDefault: Bool {
        return searchText.isEmpty && sortOrder == .relevance && !onlyPublicDomain
    }

    // Search text goes to the API, but sort and public domain
    // we do on the phone with artworks that are already loaded.
    func apply(to artworks: [Artwork]) -> [Artwork] {
        var result = artworks

        if onlyPublicDomain {
            result = result.filter { $0.isPublicDomain == true }
        }

        switch sortOrder {
        case .relevance:
            break // keep the order from the API
        case .titleAZ:
            result.sort { $0.displayTitle.lowercased() < $1.displayTitle.lowercased() }
        case .newest:
            result.sort { ($0.dateEnd ?? 0) > ($1.dateEnd ?? 0) }
        case .oldest:
            result.sort { ($0.dateEnd ?? Int.max) < ($1.dateEnd ?? Int.max) }
        }

        return result
    }
}
