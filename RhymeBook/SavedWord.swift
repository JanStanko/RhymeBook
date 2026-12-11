//
//  SavedWord.swift
//  RhymeBook - ISTE-454
//
//  Student:      Jan Stanko
//  RIT username: js2694
//  Date:         2026-12-10
//

import SwiftData
import Foundation
import SwiftUI

enum WordKind: String, CaseIterable, Identifiable{
    case rhyme
    case nearRhyme
    case meaning
    
    var id: Self {
            self
        }

    var title: String {
        switch self {
        case .rhyme:
            return "Rhymes"
        case .nearRhyme:
            return "Near Rhymes"
        case .meaning:
            return "Meanings"
        }
    }
    
    var apiParameter: String {
        switch self {
        case .rhyme:
            return "rel_rhy"
        case .nearRhyme:
            return "rel_nry"
        case .meaning:
            return "ml"
        }
    }
    
    var color: Color {
        switch self {
        case .rhyme: return .blue
        case .nearRhyme: return .orange
        case .meaning: return .mint
        }
    }
}

@Model
class SavedWord{
    var text: String
    var kindName: String
    var syllables: Int
    var savedAt: Date
    var lyric: Lyrics?
    
    init(text: String, kind: WordKind, syllables: Int) {
        self.text = text
        self.kindName = kind.rawValue
        self.syllables = syllables
        self.savedAt = Date.now
    }
    
    var kind: WordKind {
        WordKind(rawValue: kindName) ?? .rhyme
    }
}
