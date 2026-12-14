//
//  WordFinderView.swift
//  RhymeBook - ISTE-454
//
//  Student:      Jan Stanko
//  RIT username: js2694
//  Date:         2026-12-11
//

import SwiftUI
import Defaults

struct WordFinderView: View {
    //nil when the finde is opened from its tab
    let onPick: ((DatamuseWord, WordKind) -> Void)?
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var searchText: String
    @State private var results: [DatamuseWord] = []
    @State private var mode: WordKind
    @State private var searchedWord = ""
    @State private var isLoading = false
    @State private var isOffline = false
    @State private var errorMessage: String? = nil
    
    init(startWord: String = "", onPick: ((DatamuseWord, WordKind) -> Void)? = nil) {
        self.onPick = onPick
        _searchText = State(initialValue: startWord)
        _mode = State(initialValue: WordKind(rawValue: Defaults[.finderMode]) ?? .rhyme)
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(syllableCounts, id: \.self) { count in
                    Section(sectionTitle(for: count)) {
                        ForEach(results(withSyllables: count)) { result in
                            if onPick != nil {
                                Button {
                                    pick(result)
                                } label: {
                                    HStack {
                                        Text(result.word)
                                            .foregroundStyle(.primary)
                                        Spacer()
                                        Image(systemName: "plus.circle")
                                    }
                                }
                            } else {
                                Text(result.word)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Word Finder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("Mode", selection: $mode) {
                        ForEach(WordKind.allCases) { kind in
                            Text(kind.title).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                if onPick != nil {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                }
            }
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Type a word")
            .onSubmit(of: .search) {
                Task {
                    await search()
                }
            }
            .onChange(of: mode) {
                if !searchedWord.isEmpty {
                    Task {
                        await search()
                    }
                }
            }
            //opened from the editor with  a word
            .task {
                if onPick != nil && !searchText.isEmpty && searchedWord.isEmpty {
                    await search()
                }
            }
            .overlay {
                statusView
            }
        }
    }
    
    // every syllable count in results, smallest first
    private var syllableCounts: [Int] {
        Array(Set(results.map { $0.numSyllables ?? 0 })).sorted()
    }

    private func results(withSyllables count: Int) -> [DatamuseWord] {
        results.filter { ($0.numSyllables ?? 0) == count }
    }

    private func sectionTitle(for count: Int) -> String {
        if count == 0 {
            return "Unknown"
        }

        if count == 1 {
            return "1 syllable"
        }

        return "\(count) syllables"
    }
    
    @ViewBuilder
    private var statusView: some View {
        if isLoading {
            ProgressView("Searching...")
        } else if isOffline {
            ContentUnavailableView {
                Label("You're offline", systemImage: "wifi.slash")
            } description: {
                Text("Connect to the internet to find words.")
            } actions: {
                Button("Try again") {
                    Task {
                        await search()
                    }
                }
            }
        } else if let errorMessage {
            ContentUnavailableView( "Something went wrong", systemImage: "exclamationmark.triangle", description: Text(errorMessage)
            )
        } else if searchedWord.isEmpty {
            ContentUnavailableView( "Find a word", systemImage: "text.magnifyingglass", description: Text("Type a word and tap search.")
            )
        } else if results.isEmpty {
            ContentUnavailableView( "No \(mode.title.lowercased())", systemImage: "magnifyingglass", description: Text("Datamuse found nothing for \"\(searchedWord)\".")
            )
        }
    }

    private func search() async {
        let word = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        if word.isEmpty {
            return
        }

        searchedWord = word
        results = []
        isLoading = true
        isOffline = false
        errorMessage = nil

        do {
            results = try await Datamuse.search(word: word, kind: mode)
        } catch {
            if let urlError = error as? URLError,
               urlError.code == .notConnectedToInternet || urlError.code == .networkConnectionLost {
                isOffline = true
            } else {
                errorMessage = "Could not load words. Please try again."
            }
        }

        isLoading = false
    }
    
    private func pick(_ result: DatamuseWord){
        onPick?(result, mode)
        dismiss()
    }
}

#Preview {
    WordFinderView()
}
