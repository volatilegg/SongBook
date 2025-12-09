//
//  SongBookApp.swift
//  SongBook
//
//  Created by Do Duc on 9.12.2025.
//

import SwiftUI

@main
struct SongBookApp: App {
    // Initialize dependencies
    private let coreDataManager = CoreDataManager()
    private let apiService = APIService()
    private let userManager = UserManager()
    private let songbookManager: SongbookManager

    init() {
        // Initialize songbookManager
        songbookManager = SongbookManager(
            coreDataManager: coreDataManager,
            apiService: apiService
        )

        // Load initial data if database is empty
        songbookManager.loadInitialDataIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            SongListView()
                .environment(\.coreDataManager, coreDataManager)
                .environment(\.apiService, apiService)
                .environment(\.songbookManager, songbookManager)
                .environment(\.userManager, userManager)
        }
    }
}
