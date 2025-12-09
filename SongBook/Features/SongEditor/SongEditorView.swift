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
                        dismiss()
                    }
                }
            }
        }
    }

    private func saveSong() {
        if let song = song {
            song.title = title
            song.artist = artist
            song.lyrics = lyrics
            songbookManager.updateSong(song)
        } else {
            _ = songbookManager.createSong(
                title: title,
                artist: artist,
                lyrics: lyrics
            )
        }
    }
}
