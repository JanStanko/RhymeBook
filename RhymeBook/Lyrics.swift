//
//  Lyrics.swift
//  RhymeBook
//
//  Created by Jan Stanko (RIT Student) on 10.12.2026..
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
        return trimmed.isEmpty ? "Untitled" : trimmed
    }
}
