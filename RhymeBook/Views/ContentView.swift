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

// Different views
struct ContentView: View {
    var body: some View {
        TabView{
            Tab("Lyrics", systemImage: "music.note.list"){
                LyricListView()
            }
            Tab("Finder", systemImage: "text.magnifyingglass"){
                WordFinderView()
            }
            Tab("Saved", systemImage: "bookmark"){
                SavedWordsView()
            }
            Tab("Settings", systemImage: "gear"){
                SettingsView()
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Lyrics.self, SavedWord.self], inMemory: true)
}
