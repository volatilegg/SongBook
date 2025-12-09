//
//  User.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import Foundation
import Observation

@Observable
final class User {
    var username: String
    var email: String

    init(username: String, email: String) {
        self.username = username
        self.email = email
    }
}
