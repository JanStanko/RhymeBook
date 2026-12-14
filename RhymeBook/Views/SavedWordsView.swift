//
//  SavedWordsView.swift
//  RhymeBook - ISTE-454
//
//  Student:      Jan Stanko
//  RIT username: js2694
//  Date:         2026-12-11
//

import SwiftUI
import SwiftData

struct SavedWordsView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \SavedWord.savedAt, order: .reverse)
    private var savedWords: [SavedWord]
    
    // "all" or the raw value of WordKind
    @State private var filter = "all"

    private var shownWords: [SavedWord] {
        if filter == "all" {
            return savedWords
        }

        return savedWords.filter { $0.kindName == filter }
    }

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Kind", selection: $filter) {
                    Text("All").tag("all")
                    ForEach(WordKind.allCases) { kind in
                        Text(kind.title).tag(kind.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                List {
                    ForEach(shownWords) { word in
                        SavedWordRow(word: word)
                    }
                    .onDelete { offsets in
                        deleteWords(at: offsets)
                    }
                }
                .listStyle(.plain)
                .overlay {
                    if savedWords.isEmpty {
                        ContentUnavailableView(
                            "No saved words",
                            systemImage: "bookmark",
                            description: Text("Open a lyric, tap the finder button and pick a word.")
                        )
                    } else if shownWords.isEmpty {
                        ContentUnavailableView(
                            "Nothing here",
                            systemImage: "line.3.horizontal.circle",
                            description: Text("No words like this saved yet.")
                        )
                    }
                }
            }
            .navigationTitle("Saved Words")
        }
    }
    
    //deletes the swiped words from the filtered list
    private func deleteWords(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(shownWords[index])
        }
    }
}

struct SavedWordRow: View {
    let word: SavedWord

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(word.text)
                    .font(.headline)
                Text("in \(word.lyric?.displayTitle ?? "no lyric")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(word.kind.title)
                    .font(.caption)
                    .bold()
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(word.kind.color, in: Capsule())
                Text(word.syllables == 1 ? "1 syllable" : "\(word.syllables) syllables")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    SavedWordsView()
        .modelContainer(for: [Lyrics.self, SavedWord.self], inMemory: true)
}
