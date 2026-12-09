//
//  Item.swift
//  RhymeBook
//
//  Created by Viktor Pavlovic on 09.12.2026..
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
