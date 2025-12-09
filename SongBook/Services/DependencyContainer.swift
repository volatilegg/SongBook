//
//  DependencyContainer.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import SwiftUI

// MARK: - Environment Keys

private struct CoreDataManagerKey: EnvironmentKey {
    static let defaultValue = CoreDataManager()
}

private struct APIServiceKey: EnvironmentKey {
    static let defaultValue = APIService()
}

private struct SongbookManagerKey: EnvironmentKey {
    static let defaultValue: SongbookManager = {
        let coreDataManager = CoreDataManager()
        let apiService = APIService()
        return SongbookManager(
            coreDataManager: coreDataManager,
            apiService: apiService
        )
    }()
}

private struct UserManagerKey: EnvironmentKey {
    static let defaultValue = UserManager()
}

// MARK: - Environment Values Extension

extension EnvironmentValues {
    var coreDataManager: CoreDataManager {
        get { self[CoreDataManagerKey.self] }
        set { self[CoreDataManagerKey.self] = newValue }
    }

    var apiService: APIService {
        get { self[APIServiceKey.self] }
        set { self[APIServiceKey.self] = newValue }
    }

    var songbookManager: SongbookManager {
        get { self[SongbookManagerKey.self] }
        set { self[SongbookManagerKey.self] = newValue }
    }

    var userManager: UserManager {
        get { self[UserManagerKey.self] }
        set { self[UserManagerKey.self] = newValue }
    }
}
