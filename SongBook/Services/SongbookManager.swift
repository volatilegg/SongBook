//
//  SongbookManager.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import CoreData
import Foundation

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

    func createSong(title: String, artist: String, lyrics: String) -> Song? {
        let songEntity = SongEntity(context: context)
        songEntity.id = UUID()
        songEntity.title = title
        songEntity.artist = artist
        songEntity.lyrics = lyrics
        songEntity.createdAt = Date()

        do {
            try context.save()
            return Song(from: songEntity)
        } catch {
            print("Error creating song: \(error)")
            return nil
        }
    }

    /// Create song from DataModel (from API)
    func createSong(from dataModel: SongDataModel) -> Song? {
        let songEntity = dataModel.toEntity(context: context)

        do {
            try context.save()
            return Song(from: songEntity)
        } catch {
            print("Error creating song from DataModel: \(error)")
            return nil
        }
    }

    // MARK: - Update Song

    func updateSong(_ song: Song) {
        let fetchRequest: NSFetchRequest<SongEntity> = SongEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", song.id as CVarArg)

        do {
            let results = try context.fetch(fetchRequest)
            if let songEntity = results.first {
                songEntity.title = song.title
                songEntity.artist = song.artist
                songEntity.lyrics = song.lyrics
                try context.save()
            }
        } catch {
            print("Error updating song: \(error)")
        }
    }

    // MARK: - Delete Song

    func deleteSong(_ song: Song) {
        let fetchRequest: NSFetchRequest<SongEntity> = SongEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", song.id as CVarArg)

        do {
            let results = try context.fetch(fetchRequest)
            if let songEntity = results.first {
                context.delete(songEntity)
                try context.save()
            }
        } catch {
            print("Error deleting song: \(error)")
        }
    }

    // MARK: - Import from JSON

    /// Import songs from JSON file
    func importSongsFromJSON(fileName: String = "mock_songs") throws {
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
            _ = createSong(from: songDataModel)
        }
    }

    /// Import songs from API and save to CoreData
    func syncFromAPI() async throws {
        let songs = try await apiService.fetchSongs()
        for songDataModel in songs {
            _ = createSong(from: songDataModel)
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
        do {
            try importSongsFromJSON()
            print("Successfully loaded \(fetchAllSongs().count) songs from mock data")
        } catch {
            print("Error loading initial data: \(error)")
        }
    }
}
