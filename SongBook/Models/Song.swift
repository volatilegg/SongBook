//
//  Song.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import Foundation
import Observation

@Observable
final class Song: Identifiable {
    let id: UUID
    var title: String
    var artist: String
    var lyrics: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        artist: String,
        lyrics: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.lyrics = lyrics
        self.createdAt = createdAt
    }

    init(from entity: SongEntity) {
        self.id = entity.id ?? UUID()
        self.title = entity.title ?? ""
        self.artist = entity.artist ?? ""
        self.lyrics = entity.lyrics ?? ""
        self.createdAt = entity.createdAt ?? Date()
    }
}
