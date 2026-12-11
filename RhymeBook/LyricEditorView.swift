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
    @Environment(\.modelContext) private var modelContext
    @Bindable var lyric: Lyrics
    
    @State private var showFinder = false

    private var lines: [String] {
        lyric.body.components(separatedBy: "\n")
    }

    private var currentLineIndex: Int? {
        lines.lastIndex {
            !$0.trimmingCharacters(in: .whitespaces).isEmpty
        }
    }

    private var lastWordOfCurrentLine: String {
        guard let index = currentLineIndex else {
            return ""
        }

        let words = lines[index].split(separator: " ")

        guard let lastWord = words.last else {
            return ""
        }

        return String(lastWord).trimmingCharacters(in: .punctuationCharacters)
    }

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
                Text("\(lyric.words.count) saved words")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding()
        .navigationTitle(lyric.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showFinder = true
                } label: {
                    Label("Find rhymes", systemImage: "text.magnifyingglass")
                }
            }
        }
        .sheet(isPresented: $showFinder) {
            WordFinderView(startWord: lastWordOfCurrentLine) { result, kind in
                insertWord(result, kind: kind)
            }
        }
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
    
    private func insertWord(_ result: DatamuseWord, kind: WordKind) {
        var newLines = lines

        if let index = currentLineIndex {
            newLines[index] = newLines[index].trimmingCharacters(in: .whitespaces) + " " + result.word
            lyric.body = newLines.joined(separator: "\n")
        } else {
            lyric.body = result.word
        }
        
        let savedWord = SavedWord(
            text: result.word,
            kind: kind,
            syllables: result.numSyllables ?? 0
        )

        modelContext.insert(savedWord)
        savedWord.lyric = lyric
    }
}

#Preview {
    NavigationStack {
        LyricEditorView(lyric: Lyrics())
    }
    .modelContainer(for: [Lyrics.self, SavedWord.self], inMemory: true)
}
