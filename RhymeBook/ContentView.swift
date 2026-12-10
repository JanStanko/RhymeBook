//
//  ContentView.swift
//  RhymeBook - ISTE-454
//
//  Student:      Jan Stanko
//  RIT username: js2694
//  Date:         2026-12-09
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
