//
//  ArtworkService.swift
//  ArtExplorer
//

import Foundation

enum APIConstants {
    static let baseURL = "https://api.artic.edu/api/v1"
    static let imageBaseURL = "https://www.artic.edu/iiif/2"
    static let pageSize = 20
    // we ask only for the fields we use, so the response is smaller
    static let fields = "id,title,artist_display,date_display,date_end,medium_display,dimensions,place_of_origin,department_title,credit_line,description,image_id,is_public_domain"
}

// All networking code is here. View controllers just call fetchArtworks
// and get the result in a closure.
// It is a struct because it doesn't keep any state that changes.
struct ArtworkService {

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Public

    // If searchText is empty we load the normal list, otherwise we use the search endpoint.
    // Returns the task so the caller can cancel it (for example when the search changes).
    @discardableResult
    func fetchArtworks(searchText: String, page: Int, completion: @escaping (Result<ArtworksResponse, NetworkError>) -> Void) -> URLSessionDataTask? {
        guard let url = makeArtworksURL(searchText: searchText, page: page) else {
            completion(.failure(.invalidURL))
            return nil
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 15
        // AIC asks apps to send this header so they know who uses the API (no API key needed)
        request.setValue("ArtExplorer (iOS student project)", forHTTPHeaderField: "AIC-User-Agent")

        let task = session.dataTask(with: request) { data, response, error in
            let result = handleResponse(data: data, response: response, error: error)

            // dataTask calls us on a background thread, but UI can only be updated on main
            DispatchQueue.main.async {
                completion(result)
            }
        }
        task.resume()
        return task
    }

    // MARK: - Private

    private func makeArtworksURL(searchText: String, page: Int) -> URL? {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let path = query.isEmpty ? "/artworks" : "/artworks/search"

        guard var components = URLComponents(string: APIConstants.baseURL + path) else {
            return nil
        }

        var queryItems = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "limit", value: String(APIConstants.pageSize)),
            URLQueryItem(name: "fields", value: APIConstants.fields)
        ]
        if !query.isEmpty {
            queryItems.append(URLQueryItem(name: "q", value: query))
        }
        components.queryItems = queryItems

        return components.url
    }

    private func handleResponse(data: Data?, response: URLResponse?, error: Error?) -> Result<ArtworksResponse, NetworkError> {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .cancelled:
                return .failure(.cancelled)
            case .notConnectedToInternet, .networkConnectionLost, .timedOut:
                return .failure(.noInternet)
            default:
                return .failure(.unknown)
            }
        }

        if error != nil {
            return .failure(.unknown)
        }

        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            return .failure(.serverError(httpResponse.statusCode))
        }

        guard let data = data else {
            return .failure(.unknown)
        }

        do {
            let decoded = try JSONDecoder().decode(ArtworksResponse.self, from: data)
            return .success(decoded)
        } catch {
            print("Decoding error: \(error)")
            return .failure(.decodingFailed)
        }
    }
}
