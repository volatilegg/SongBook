//
//  SongListContentView.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import SwiftUI

struct SongListContentView: View {
    @Environment(\.songbookManager) private var songbookManager
    @State private var songs: [Song] = []
    @State private var showingEditor = false
    @State private var isDeleting = false
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        List(songs) { song in
            NavigationLink(destination: SongDetailView(song: song)) {
                VStack(alignment: .leading) {
                    Text(song.title)
                        .font(.headline)
                    Text(song.artist)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .swipeActions(edge: .trailing) {
                Button(role: .destructive) {
                    deleteSong(song)
                } label: {
                    Label("Delete", systemImage: "trash")
                }

                Button {
                    // Edit song
                    showingEditor = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
                .tint(.blue)
            }
        }
        .navigationTitle("Songs")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingEditor = true
                } label: {
                    Label("Add Song", systemImage: "plus")
                }
            }
        }
        .sheet(
            isPresented: $showingEditor,
            onDismiss: {
                loadSongs()
            }
        ) {
            SongEditorView()
        }
        .onAppear {
            loadSongs()
        }
        .refreshable {
            loadSongs()
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") {}
        } message: {
            Text(errorMessage)
        }
        .disabled(isDeleting)
    }

    private func loadSongs() {
        songs = songbookManager.fetchAllSongs()
    }

    private func deleteSong(_ song: Song) {
        isDeleting = true
        Task {
            do {
                try await songbookManager.deleteSong(song)
                loadSongs()
                isDeleting = false
            } catch {
                errorMessage = error.localizedDescription
                showError = true
                isDeleting = false
            }
        }
    }
}

#Preview {
    SongListContentView()
}
