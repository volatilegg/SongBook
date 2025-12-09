//
//  SongDetailView.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import SwiftUI

struct SongDetailView: View {
    let song: Song

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(song.artist)
                    .font(.title2)
                    .foregroundStyle(.secondary)

                Divider()

                Text(song.lyrics)
                    .font(.body)
            }
            .padding()
        }
        .navigationTitle(song.title)
    }
}
