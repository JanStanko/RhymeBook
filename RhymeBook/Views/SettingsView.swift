//
//  SettingsView.swift
//  RhymeBook - ISTE-454
//
//  Student:      Jan Stanko
//  RIT username: js2694
//  Date:         2026-12-13
//

import SwiftUI
import Defaults

//keys for Defaults package, finder mode is saved as WordKind raw value
extension Defaults.Keys {
    static let editorFontSize = Key<Double>("editorFontSize", default: 17)
    static let finderMode = Key<String>("finderMode", default: "rhyme")
}

struct SettingsView: View {
    @Default(.editorFontSize) private var editorFontSize
    @Default(.finderMode) private var finderMode

    var body: some View {
        NavigationStack {
            Form {
                Section("Editor") {
                    Stepper("Font size: \(Int(editorFontSize))", value: $editorFontSize, in: 12...32, step: 1)

                    Text("Every word I write is a song")
                        .font(.system(size: editorFontSize))
                }

                Section {
                    Picker("Default mode", selection: $finderMode) {
                        ForEach(WordKind.allCases) { kind in
                            Text(kind.title).tag(kind.rawValue)
                        }
                    }
                } header: {
                    Text("Word Finder")
                } footer: {
                    Text("The mode the word finder starts with.")
                }

                Section {
                    Button("Reset to defaults") {
                        Defaults.reset(.editorFontSize, .finderMode)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
