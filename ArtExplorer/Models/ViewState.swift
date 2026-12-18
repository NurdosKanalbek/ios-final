//
//  ViewState.swift
//  ArtExplorer
//

import Foundation

// What the list screen is showing right now
enum ViewState {
    case loading
    case loaded
    case empty(String)
    case error(String)
}
