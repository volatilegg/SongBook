//
//  MainView.swift
//  SongBook
//
//  Created on 2025-12-09.
//

import SwiftUI

enum NavigationItem: Hashable {
    case songs
    case profile
}

struct MainView: View {
    @State private var selection: NavigationItem? = .songs

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                NavigationLink(value: NavigationItem.songs) {
                    Label("Songs", systemImage: "music.note.list")
                }

                NavigationLink(value: NavigationItem.profile) {
                    Label("Profile", systemImage: "person.circle")
                }
            }
            .navigationTitle("SongBook")
        } detail: {
            switch selection {
                case .songs:
                    SongListContentView()
                case .profile:
                    UserProfileView()
                case .none:
                    Text("Select an item")
                        .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    MainView()
}
