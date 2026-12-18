//
//  FavoritesStore.swift
//  ArtExplorer
//

import Foundation

// Keeps favorite artworks and user ratings on the phone (in UserDefaults).
// This is a class with one shared object, because every screen must work with
// the SAME data: detail screen adds a favorite -> favorites tab shows it.
// A struct would be copied, and each screen would have its own copy.
final class FavoritesStore {

    static let shared = FavoritesStore()

    private let defaults = UserDefaults.standard
    private let favoritesKey = "favorite_artworks"
    private let ratingsKey = "artwork_ratings"

    private(set) var favorites: [Artwork] = []
    private var ratings: [Int: ArtworkRating] = [:] // key is artwork id

    private init() {
        load()
    }

    // MARK: - Favorites

    func isFavorite(_ artwork: Artwork) -> Bool {
        return favorites.contains { $0.id == artwork.id }
    }

    func toggleFavorite(_ artwork: Artwork) {
        if isFavorite(artwork) {
            favorites.removeAll { $0.id == artwork.id }
        } else {
            favorites.insert(artwork, at: 0) // newest on top
        }
        save()
    }

    func removeFavorite(at index: Int) {
        guard favorites.indices.contains(index) else { return }
        favorites.remove(at: index)
        save()
    }

    // MARK: - Ratings

    func rating(for artworkId: Int) -> ArtworkRating? {
        return ratings[artworkId]
    }

    func setRating(_ rating: ArtworkRating, for artworkId: Int) {
        ratings[artworkId] = rating
        save()
    }

    // MARK: - Saving and loading

    private func save() {
        do {
            let favoritesData = try JSONEncoder().encode(favorites)
            let ratingsData = try JSONEncoder().encode(ratings)
            defaults.set(favoritesData, forKey: favoritesKey)
            defaults.set(ratingsData, forKey: ratingsKey)
        } catch {
            print("Could not save favorites: \(error)")
        }
    }

    private func load() {
        if let data = defaults.data(forKey: favoritesKey),
           let savedFavorites = try? JSONDecoder().decode([Artwork].self, from: data) {
            favorites = savedFavorites
        }

        if let data = defaults.data(forKey: ratingsKey),
           let savedRatings = try? JSONDecoder().decode([Int: ArtworkRating].self, from: data) {
            ratings = savedRatings
        }
    }
}
