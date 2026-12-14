//
//  LyricListView.swift
//  RhymeBook - ISTE-454
//
//  Student:      Jan Stanko
//  RIT username: js2694
//  Date:         2026-12-10
//

import SwiftUI
import SwiftData

struct LyricListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Lyrics.updatedAt, order: .reverse)
    private var lyrics: [Lyrics]

    @State private var searchText = ""
    @State private var path: [Lyrics] = []
    @State private var lyricToDelete: Lyrics? = nil
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationStack(path: $path) {
            List {
                ForEach(filteredLyrics) { lyric in
                    NavigationLink(value: lyric) {
                        LyricRow(lyric: lyric)
                    }
                    .swipeActions(edge: .trailing) {
                        Button {
                            lyricToDelete = lyric
                            showDeleteConfirm = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        .tint(.red)
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("Lyrics")
            .navigationDestination(for: Lyrics.self) {
                lyric in LyricEditorView(lyric: lyric)
            }
            .searchable(text: $searchText, prompt: "Search lyrics")
            .overlay {
                if filteredLyrics.isEmpty {
                    if searchText.isEmpty {
                        ContentUnavailableView( "No lyrics yet", systemImage: "music.note", description: Text("Tap + to start writing your first lyric.")
                        )
                    } else {
                        ContentUnavailableView.search(text: searchText)
                    }
                }
            }
            .alert("Delete this lyric?", isPresented: $showDeleteConfirm) {
                Button("Delete", role: .destructive) {
                    if let lyricToDelete {
                        modelContext.delete(lyricToDelete)
                    }

                    lyricToDelete = nil
                }

                Button("Cancel", role: .cancel) {
                    lyricToDelete = nil
                }
            } message: {
                Text("\"\(lyricToDelete?.displayTitle ?? "")\" and its saved words will be deleted.")
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        // make new empty lyric, save and open
                        let newLyric = Lyrics()
                        modelContext.insert(newLyric)
                        path.append(newLyric)
                    } label: {
                        Label("Add Lyric", systemImage: "plus")
                    }
                }
            }
        }
    }
    
    //shows all lyrics or only the ones with matching words or title
    private var filteredLyrics: [Lyrics] {
        lyrics.filter {
            lyric in searchText.isEmpty || lyric.title.localizedStandardContains(searchText) || lyric.body.localizedStandardContains(searchText)
        }
    }
}

struct LyricRow: View {
    let lyric: Lyrics

    private var firstLine: String {
        let lines = lyric.body.components(separatedBy: "\n")

        for line in lines {
            if !line.trimmingCharacters(in: .whitespaces).isEmpty {
                return line
            }
        }
        return "No text yet"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(lyric.displayTitle)
                .font(.system(.headline, design: .serif))

            Text(firstLine)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Text("Edited \(lyric.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    LyricListView()
        .modelContainer(for: [Lyrics.self, SavedWord.self], inMemory: true)
}
