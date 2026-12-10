//
//  RhymeBookApp.swift
//  RhymeBook - ISTE-454
//
//  Student:      Jan Stanko
//  RIT username: js2694
//  Date:         2026-12-09
//

import SwiftUI
import SwiftData

@main
struct RhymeBookApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Lyrics.self,
            SavedWord.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
