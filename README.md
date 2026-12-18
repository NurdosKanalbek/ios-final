# Art Explorer

UIKit app for browsing artworks from the Art Institute of Chicago: search the collection, open an artwork, save it to favorites and rate it.

**Team:** Nurdos, Alikhan

## API

[Art Institute of Chicago API](https://api.artic.edu/docs/) — free public API, no API key needed.

- List: `GET https://api.artic.edu/api/v1/artworks?page=1&limit=20&fields=...`
- Search: `GET https://api.artic.edu/api/v1/artworks/search?q=cats&page=1&limit=20&fields=...`
- Images (IIIF): `https://www.artic.edu/iiif/2/{image_id}/full/843,/0/default.jpg`

## Screens

| Screen | What it does |
| --- | --- |
| Artworks (tab 1) | List of artworks from the API, custom cell, pull to refresh, loads next page when you scroll down |
| Filter & Sort (modal) | Search text, sort order, "only public domain" switch. Sends the filter back to the list with a **delegate** |
| Artwork detail | Big picture, title, artist, info and description. Add to favorites |
| Rate (modal) | 1–5 stars and a short note. Sends the rating back to the detail screen with a **closure** |
| Favorites (tab 2) | Saved artworks (UserDefaults), swipe to delete |

## Screenshots

| List | Loading | Error | Filter |
| --- | --- | --- | --- |
| ![](docs/screenshots/list.png) | ![](docs/screenshots/loading.png) | ![](docs/screenshots/error.png) | ![](docs/screenshots/filter.png) |

| Detail | Rate | Favorites | Launch screen |
| --- | --- | --- | --- |
| ![](docs/screenshots/detail.png) | ![](docs/screenshots/rating.png) | ![](docs/screenshots/favorites.png) | ![](docs/screenshots/launch.png) |

## Swift packages

- **[Kingfisher](https://github.com/onevcat/Kingfisher)** (8.x, added through SPM) — downloads and caches images. We have many pictures in the table, and Kingfisher caches them in memory and on disk, so scrolling is fast and pictures don't download again. It also lets us cancel a download in `prepareForReuse`, so a reused cell never shows the wrong image.

## Project structure

```
ArtExplorer/
├── App/             AppDelegate, SceneDelegate
├── Models/          Artwork, ArtworksResponse, ArtworkFilter, ArtworkRating, ViewState
├── Network/         ArtworkService (URLSession + Codable), NetworkError
├── Storage/         FavoritesStore (UserDefaults)
├── Views/           ArtworkCell, FavoriteCell, ReusableCell protocol
├── Extensions/      UIImageView+Artwork, UIViewController+Alert, String+HTML
├── Controllers/     List/, Detail/, Favorites/
└── Base.lproj/      Main, Detail, Favorites, LaunchScreen storyboards
```

We used separate storyboards (Main / Detail / Favorites) so we don't get merge conflicts when we both work on UI at the same time.

## Who did what

**Nurdos**
- Project setup, `.gitignore`, Kingfisher through SPM
- Models + Codable / CodingKeys (`Artwork`, `ArtworksResponse`)
- Networking: `ArtworkService` (URLSession, main thread, errors), `NetworkError`
- List screen: `ArtworksViewController`, custom `ArtworkCell`, `ReusableCell` protocol, loading / error / empty states (`ViewState` enum), pagination, pull to refresh
- Filter screen + custom delegate protocol `FilterViewControllerDelegate`, `ArtworkFilter` / `SortOrder`
- `Main.storyboard` (tab bar, navigation, list, filter)

**Alikhan**
- Detail screen: `ArtworkDetailViewController` with scroll view and stack views
- Rating screen (modal) + sending data back with a closure, `ArtworkRating`
- Favorites tab: `FavoritesViewController`, `FavoriteCell`, swipe to delete
- `FavoritesStore` (saving to UserDefaults with Codable)
- `String+HTML` extension for the description
- `Detail.storyboard`, `Favorites.storyboard`, app icon, launch screen

## How to run

1. Open `ArtExplorer.xcodeproj` in Xcode (16 or newer).
2. Wait until Xcode downloads Kingfisher (File → Packages → Resolve Package Versions if it doesn't start).
3. Choose any iPhone simulator and press Run.
