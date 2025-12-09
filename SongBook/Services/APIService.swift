//
//  APIService.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import Foundation

final class APIService {
    init() {}

    // MARK: - Fetch Songs from Local JSON

    func fetchSongs() async throws -> [SongDataModel] {
        guard let url = Bundle.main.url(forResource: "mock_songs", withExtension: "json") else {
            throw NSError(
                domain: "APIService",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "Mock JSON file not found"]
            )
        }

        let data = try Data(contentsOf: url)
        let response = try JSONDecoder().decode(SongsResponse.self, from: data)
        return response.songs
    }

    // MARK: - Create Song (Mock)

    func createSong(_ song: SongDataModel) async throws -> SongDataModel {
        // Mock implementation - just return the song with current timestamp
        return song
    }

    // MARK: - Update Song (Mock)

    func updateSong(_ song: SongDataModel) async throws -> SongDataModel {
        // Mock implementation - just return the updated song
        return song
    }

    // MARK: - Delete Song (Mock)

    func deleteSong(id: String) async throws {
        // Mock implementation - no-op
    }
}

// MARK: - Response Models

struct SongsResponse: Codable {
    let songs: [SongDataModel]
}
