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
import Defaults

struct LyricEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var lyric: Lyrics
    @Default(.editorFontSize) private var editorFontSize
    @State private var showFinder = false

    private var lines: [String] {
        lyric.body.components(separatedBy: "\n")
    }
    
    // last line that has text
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
        VStack(alignment: .leading, spacing: 8) {
            TextField("Title", text: $lyric.title)
                .font(.system(.title2, design: .monospaced))
                .bold()
            
            Divider()

            TextEditor(text: $lyric.body)
                .font(.system(size: editorFontSize, design: .rounded))
                .overlay(alignment: .topLeading){
                    if lyric.body.isEmpty {
                        Text("Start writing...")
                            .font(.system(size: editorFontSize))
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                            .padding(.leading, 5)
                            .allowsHitTesting(false)
                    }
                }

            HStack {
                Text("\(lyric.wordCount) words - \(lyric.lineCount) lines")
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
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: lyric.shareText, subject: Text(lyric.displayTitle)) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $showFinder) {
            WordFinderView(startWord: lastWordOfCurrentLine) {result, kind in insertWord(result, kind: kind)
            }
        }
        .onChange(of: lyric.title) {
            lyric.updatedAt = .now
        }
        .onChange(of: lyric.body) {
            lyric.updatedAt = .now
        }
    }
    
    //adds the word to end of current line and saves to lyrics
    private func insertWord(_ result: DatamuseWord, kind: WordKind) {
        var newLines = lines

        if let index = currentLineIndex {
            newLines[index] = newLines[index].trimmingCharacters(in: .whitespaces) + " " + result.word
            lyric.body = newLines.joined(separator: "\n")
        } else {
            lyric.body = result.word
        }
        
        let savedWord = SavedWord(text: result.word, kind: kind, syllables: result.numSyllables ?? 0)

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
