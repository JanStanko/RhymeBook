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

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredLyrics) { lyric in
                    NavigationLink {
                        LyricEditorView(lyric: lyric)
                    } label: {
                        VStack(alignment: .leading) {
                            Text(lyric.displayTitle)
                                .font(.headline)

                            Text(lyric.updatedAt, style: .date)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: deleteLyrics)
            }
            .navigationTitle("My Lyrics")
            .searchable(text: $searchText, prompt: "Search lyrics")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        let newLyric = Lyrics()
                        modelContext.insert(newLyric)
                    } label: {
                        Label("Add Lyric", systemImage: "plus")
                    }
                }
            }
        }
    }

    private var filteredLyrics: [Lyrics] {
        if searchText.isEmpty {
            return lyrics
        }

        return lyrics.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.body.localizedCaseInsensitiveContains(searchText)
        }
    }

    private func deleteLyrics(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredLyrics[index])
        }
    }
}

#Preview {
    LyricListView()
}
