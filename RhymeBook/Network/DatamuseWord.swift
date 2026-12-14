//
//  DatamuseWord.swift
//  RhymeBook - ISTE-454
//
//  Student:      Jan Stanko
//  RIT username: js2694
//  Date:         2026-12-11
//

import Foundation
import SwiftData

struct DatamuseWord: Codable, Identifiable {
    let word: String
    let score: Int?
    let numSyllables: Int?
    
    var id: String {
        word
    }
}

// asks Datamuse for words and returns a list
struct Datamuse {
    static func search(word: String, kind: WordKind) async throws -> [DatamuseWord] {
        //builds the URL
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.datamuse.com"
        components.path = "/words"
        
        // md=s adds syllable counst, max = 50 limits the result
        components.queryItems = [
            URLQueryItem(name: kind.apiParameter, value: word),
            URLQueryItem(name: "md", value: "s"),
            URLQueryItem(name: "max", value: "50")
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        let (data, _) = try await URLSession.shared.data(from: url)

        // turn JSON into DatamuseWord object
        return try JSONDecoder().decode([DatamuseWord].self, from: data)
    }
}
