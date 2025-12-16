//
//  SongEditorView.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import SwiftUI

struct SongEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.songbookManager) private var songbookManager

    let song: Song?
    @State private var title: String
    @State private var artist: String
    @State private var lyrics: String
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isSaving = false

    init(song: Song? = nil) {
        self.song = song
        _title = State(initialValue: song?.title ?? "")
        _artist = State(initialValue: song?.artist ?? "")
        _lyrics = State(initialValue: song?.lyrics ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Song Details") {
                    TextField("Title", text: $title)
                    TextField("Artist", text: $artist)
                }

                Section("Lyrics") {
                    TextEditor(text: $lyrics)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle(song != nil ? "Edit Song" : "New Song")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSong()
                    }
                    .disabled(isSaving)
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func saveSong() {
        isSaving = true
        Task {
            do {
                try await songbookManager.saveSong(
                    existingSong: song,
                    title: title,
                    artist: artist,
                    lyrics: lyrics
                )
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
                isSaving = false
            }
        }
    }
}
