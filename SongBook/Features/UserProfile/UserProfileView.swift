//
//  UserProfileView.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import SwiftUI

struct UserProfileView: View {
    @Environment(\.userManager) private var userManager
    @State private var username: String = ""
    @State private var email: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("User Information") {
                    TextField("Username", text: $username)
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                }

                Section {
                    Button("Save") {
                        saveProfile()
                    }
                }
            }
            .navigationTitle("Profile")
            .onAppear {
                loadProfile()
            }
        }
    }

    private func loadProfile() {
        if let user = userManager.currentUser {
            username = user.username
            email = user.email
        }
    }

    private func saveProfile() {
        userManager.updateUser(username: username, email: email)
    }
}

#Preview {
    UserProfileView()
}
