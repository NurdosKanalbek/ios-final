//
//  NetworkError.swift
//  ArtExplorer
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case noInternet
    case serverError(Int)
    case decodingFailed
    case cancelled
    case unknown

    // Text that we show to the user
    var message: String {
        switch self {
        case .invalidURL:
            return "Something is wrong with the request."
        case .noInternet:
            return "No internet connection. Check your network and try again."
        case .serverError(let code):
            return "Server error (\(code)). Please try again later."
        case .decodingFailed:
            return "Could not read the data from the server."
        case .cancelled:
            return "Request was cancelled."
        case .unknown:
            return "Something went wrong. Please try again."
        }
    }
}
