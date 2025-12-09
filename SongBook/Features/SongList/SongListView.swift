//
//  SongListView.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import SwiftUI

struct SongListView: View {
    @Environment(\.songbookManager) private var songbookManager
    @State private var songs: [Song] = []

    var body: some View {
        NavigationStack {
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
            }
            .navigationTitle("Songs")
            .onAppear {
                loadSongs()
            }
        }
    }

    private func loadSongs() {
        songs = songbookManager.fetchAllSongs()
    }
}

#Preview {
    SongListView()
}
