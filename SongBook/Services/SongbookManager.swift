//
//  SongbookManager.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import CoreData
import Foundation

enum SongbookError: LocalizedError {
    case failedToCreate
    case failedToUpdate
    case failedToDelete
    case songNotFound

    var errorDescription: String? {
        switch self {
            case .failedToCreate:
                return "Failed to create song"
            case .failedToUpdate:
                return "Failed to update song"
            case .failedToDelete:
                return "Failed to delete song"
            case .songNotFound:
                return "Song not found"
        }
    }
}

final class SongbookManager {
    private let coreDataManager: CoreDataManager
    private let apiService: APIService

    private var context: NSManagedObjectContext {
        return coreDataManager.context
    }

    init(coreDataManager: CoreDataManager, apiService: APIService) {
        self.coreDataManager = coreDataManager
        self.apiService = apiService
    }

    // MARK: - Fetch Songs

    func fetchAllSongs() -> [Song] {
        let fetchRequest: NSFetchRequest<SongEntity> = SongEntity.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]

        do {
            let songEntities = try context.fetch(fetchRequest)
            return songEntities.map { Song(from: $0) }
        } catch {
            print("Error fetching songs: \(error)")
            return []
        }
    }

    /// Check if database is empty
    func isEmpty() -> Bool {
        let fetchRequest: NSFetchRequest<SongEntity> = SongEntity.fetchRequest()
        fetchRequest.fetchLimit = 1

        do {
            let count = try context.count(for: fetchRequest)
            return count == 0
        } catch {
            print("Error checking if database is empty: \(error)")
            return true
        }
    }

    // MARK: - Create Song

    @discardableResult
    func createSong(title: String, artist: String, lyrics: String) async throws -> Song {
        return try await withCheckedThrowingContinuation { continuation in
            coreDataManager.persistentContainer.performBackgroundTask { context in
                let songEntity = SongEntity(context: context)
                songEntity.id = UUID()
                songEntity.title = title
                songEntity.artist = artist
                songEntity.lyrics = lyrics
                songEntity.createdAt = Date()

                do {
                    try context.save()
                    let song = Song(from: songEntity)
                    continuation.resume(returning: song)
                } catch {
                    print("Error creating song: \(error)")
                    continuation.resume(throwing: SongbookError.failedToCreate)
                }
            }
        }
    }

    /// Create song from DataModel (from API)
    @discardableResult
    func createSong(from dataModel: SongDataModel) async throws -> Song {
        return try await withCheckedThrowingContinuation { continuation in
            coreDataManager.persistentContainer.performBackgroundTask { context in
                let songEntity = dataModel.toEntity(context: context)

                do {
                    try context.save()
                    let song = Song(from: songEntity)
                    continuation.resume(returning: song)
                } catch {
                    print("Error creating song from DataModel: \(error)")
                    continuation.resume(throwing: SongbookError.failedToCreate)
                }
            }
        }
    }

    // MARK: - Update Song

    func updateSong(_ song: Song) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            coreDataManager.persistentContainer.performBackgroundTask { context in
                let fetchRequest: NSFetchRequest<SongEntity> = SongEntity.fetchRequest()
                fetchRequest.predicate = NSPredicate(format: "id == %@", song.id as CVarArg)

                do {
                    let results = try context.fetch(fetchRequest)
                    guard let songEntity = results.first else {
                        continuation.resume(throwing: SongbookError.songNotFound)
                        return
                    }

                    songEntity.title = song.title
                    songEntity.artist = song.artist
                    songEntity.lyrics = song.lyrics
                    try context.save()
                    continuation.resume()
                } catch let error as SongbookError {
                    continuation.resume(throwing: error)
                } catch {
                    print("Error updating song: \(error)")
                    continuation.resume(throwing: SongbookError.failedToUpdate)
                }
            }
        }
    }

    // MARK: - Save Song (Create or Update)

    /// Save song - creates new song if existingSong is nil, otherwise updates existing song
    @discardableResult
    func saveSong(
        existingSong: Song?,
        title: String,
        artist: String,
        lyrics: String
    ) async throws -> Song {
        if let existingSong = existingSong {
            // Update existing song
            existingSong.title = title
            existingSong.artist = artist
            existingSong.lyrics = lyrics
            try await updateSong(existingSong)
            return existingSong
        } else {
            // Create new song
            return try await createSong(title: title, artist: artist, lyrics: lyrics)
        }
    }

    // MARK: - Delete Song

    func deleteSong(_ song: Song) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            coreDataManager.persistentContainer.performBackgroundTask { context in
                let fetchRequest: NSFetchRequest<SongEntity> = SongEntity.fetchRequest()
                fetchRequest.predicate = NSPredicate(format: "id == %@", song.id as CVarArg)

                do {
                    let results = try context.fetch(fetchRequest)
                    guard let songEntity = results.first else {
                        continuation.resume(throwing: SongbookError.songNotFound)
                        return
                    }

                    context.delete(songEntity)
                    try context.save()
                    continuation.resume()
                } catch let error as SongbookError {
                    continuation.resume(throwing: error)
                } catch {
                    print("Error deleting song: \(error)")
                    continuation.resume(throwing: SongbookError.failedToDelete)
                }
            }
        }
    }

    // MARK: - Import from JSON

    /// Import songs from JSON file
    func importSongsFromJSON(fileName: String = "mock_songs") async throws {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw NSError(
                domain: "SongbookManager",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "JSON file not found"]
            )
        }

        let data = try Data(contentsOf: url)
        let response = try JSONDecoder().decode(SongsResponse.self, from: data)

        for songDataModel in response.songs {
            try await createSong(from: songDataModel)
        }
    }

    /// Import songs from API and save to CoreData
    func syncFromAPI() async throws {
        let songs = try await apiService.fetchSongs()
        for songDataModel in songs {
            try await createSong(from: songDataModel)
        }
    }

    /// Clear all songs from CoreData
    func clearAllSongs() {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = SongEntity.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)

        do {
            try context.execute(deleteRequest)
            try context.save()
        } catch {
            print("Error clearing songs: \(error)")
        }
    }

    /// Load initial data if database is empty
    func loadInitialDataIfNeeded() {
        guard isEmpty() else {
            print("Database already contains songs, skipping initial data load")
            return
        }

        print("Database is empty, loading mock data...")
        Task {
            do {
                try await importSongsFromJSON()
                print("Successfully loaded \(fetchAllSongs().count) songs from mock data")
            } catch {
                print("Error loading initial data: \(error)")
            }
        }
    }
}
