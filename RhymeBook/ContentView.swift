//
//  ContentView.swift
//  RhymeBook
//
//  Created by Jan Stanko on 09.12.2026..
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        LyricListView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Lyrics.self, SavedWord.self], inMemory: true)
}
