//
//  ReusableCell.swift
//  ArtExplorer
//

import UIKit

// Every custom cell uses its class name as the reuse identifier.
// In the storyboard the prototype cell identifier must be the same as the class name.
protocol ReusableCell {
    static var reuseIdentifier: String { get }
}

extension ReusableCell {
    // default implementation, so cells don't need to write it again
    static var reuseIdentifier: String {
        return String(describing: self)
    }
}
