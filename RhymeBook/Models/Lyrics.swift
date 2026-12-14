//
//  Lyrics.swift
//  RhymeBook - ISTE-454
//
//  Student:      Jan Stanko
//  RIT username: js2694
//  Date:         2026-12-10
//

import Foundation
import SwiftData

@Model
class Lyrics{
    var id: UUID
    var title: String
    var body: String
    var createdAt: Date
    var updatedAt: Date
    
    //deleting a lyrics deletes the saved words
    @Relationship(deleteRule: .cascade, inverse: \SavedWord.lyric)
    var words: [SavedWord] = []
    
    init( title: String = "", body: String = "") {
        self.id = UUID()
        self.title = title
        self.body = body
        self.createdAt = Date.now
        self.updatedAt = Date.now
    }
    
    var displayTitle: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "Untitled"
        }
        return trimmed
    }
    
    var wordCount: Int {
        body.split{$0.isWhitespace}.count
    }
    
    // only lines with text are counted
    var lineCount: Int {
        var count = 0

        for line in body.components(separatedBy: "\n") {
            if !line.trimmingCharacters(in: .whitespaces).isEmpty {
                count += 1
            }
        }
        return count
    }
    
    var shareText: String {
        "\(displayTitle)\n\n\(body)"
    }
}
