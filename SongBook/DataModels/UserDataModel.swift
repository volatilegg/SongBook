//
//  UserDataModel.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import Foundation

/// Data model for API responses
struct UserDataModel: Codable {
    let username: String
    let email: String
}

// MARK: - Conversion Extensions

extension UserDataModel {
    /// Convert DataModel to Domain Model
    func toDomainModel() -> User {
        return User(username: username, email: email)
    }
}

extension User {
    /// Convert Domain Model to DataModel
    func toDataModel() -> UserDataModel {
        return UserDataModel(username: username, email: email)
    }
}
