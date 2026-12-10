//
//  LyricEditorView.swift
//  RhymeBook - ISTE-454
//
//  Student:      Jan Stanko
//  RIT username: js2694
//  Date:         2026-12-10
//


import SwiftUI
import SwiftData

struct LyricEditorView: View {
    @Bindable var lyric: Lyrics

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            TextField("Title", text: $lyric.title)
                .font(.headline)
                .fontWeight(.semibold)

            TextEditor(text: $lyric.body)
                .scrollContentBackground(.hidden)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack {
                Text("Words: \(wordCount)")
                Spacer()
                Text("Characters: \(lyric.body.count)")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding()
        .navigationTitle(lyric.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: lyric.title) {
            lyric.updatedAt = .now
        }
        .onChange(of: lyric.body) {
            lyric.updatedAt = .now
        }
    }

    private var wordCount: Int {
        lyric.body.split(whereSeparator: { $0.isWhitespace }).count
    }
}

#Preview {
    NavigationStack {
        LyricEditorView(lyric: Lyrics())
    }
    .modelContainer(for: [Lyrics.self, SavedWord.self], inMemory: true)
}
