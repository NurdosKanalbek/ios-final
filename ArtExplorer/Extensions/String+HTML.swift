//
//  String+HTML.swift
//  ArtExplorer
//

import Foundation

extension String {

    // "description" from the API has html like <p>Some <em>text</em></p>,
    // we just remove the tags and show plain text
    var withoutHTMLTags: String {
        let noTags = replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        return noTags
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
