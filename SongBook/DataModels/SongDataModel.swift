//
//  SongDataModel.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import CoreData
import Foundation

/// Data model for API responses
struct SongDataModel: Codable {
    let id: String
    let title: String
    let artist: String
    let lyrics: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case artist
        case lyrics
        case createdAt = "created_at"
    }
}

// MARK: - Conversion Extensions

extension SongDataModel {
    /// Convert DataModel to CoreData Entity
    func toEntity(context: NSManagedObjectContext) -> SongEntity {
        let entity = SongEntity(context: context)
        entity.id = UUID(uuidString: id) ?? UUID()
        entity.title = title
        entity.artist = artist
        entity.lyrics = lyrics
        entity.createdAt = ISO8601DateFormatter().date(from: createdAt) ?? Date()
        return entity
    }

    /// Convert DataModel to Domain Model
    func toDomainModel() -> Song {
        return Song(
            id: UUID(uuidString: id) ?? UUID(),
            title: title,
            artist: artist,
            lyrics: lyrics,
            createdAt: ISO8601DateFormatter().date(from: createdAt) ?? Date()
        )
    }
}

extension Song {
    /// Convert Domain Model to DataModel
    func toDataModel() -> SongDataModel {
        return SongDataModel(
            id: id.uuidString,
            title: title,
            artist: artist,
            lyrics: lyrics,
            createdAt: ISO8601DateFormatter().string(from: createdAt)
        )
    }
}
