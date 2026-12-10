//
//  SavedWord.swift
//  RhymeBook
//
//  Created by Jan Stanko (RIT Student) on 10.12.2026..
//

import SwiftData
import Foundation

enum WordKind: String{
    case rhyme
    case nearRhyme
    case meaning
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
}
