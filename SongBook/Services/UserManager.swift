//
//  UserManager.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import Foundation

final class UserManager {
    private let userDefaults: UserDefaults
    private let usernameKey = "username"
    private let emailKey = "email"

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    var currentUser: User? {
        get {
            guard let username = userDefaults.string(forKey: usernameKey) else {
                return nil
            }
            let email = userDefaults.string(forKey: emailKey) ?? ""
            return User(username: username, email: email)
        }
        set {
            if let user = newValue {
                userDefaults.set(user.username, forKey: usernameKey)
                userDefaults.set(user.email, forKey: emailKey)
            } else {
                userDefaults.removeObject(forKey: usernameKey)
                userDefaults.removeObject(forKey: emailKey)
            }
        }
    }

    func updateUser(username: String, email: String) {
        currentUser = User(username: username, email: email)
    }

    func logout() {
        currentUser = nil
    }
}
