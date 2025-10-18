//
//  MainTabView.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import SwiftUI

struct MainTabView: View {

    @StateObject private var photoManager = PhotoManager()

    @StateObject private var settings = AppSettings()

    init() {
        // Customize tab bar appearance
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()

        // Background với blur effect
        appearance.backgroundColor = UIColor(white: 0.1, alpha: 0.95)

        // Màu của selected item
        appearance.stackedLayoutAppearance.selected.iconColor =
            UIColor.systemBlue
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.systemBlue,
            .font: UIFont.systemFont(ofSize: 11, weight: .semibold),
        ]

        // Màu của unselected item
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.systemGray
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.systemGray,
            .font: UIFont.systemFont(ofSize: 11, weight: .regular),
        ]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        TabView {
            LiveGuidanceView()
                .environmentObject(settings)
                .environmentObject(photoManager)
                .tabItem {
                    Label("Camera", systemImage: "camera.fill")
                }

            LibraryView()
                .environmentObject(photoManager)
                .tabItem {
                    Label("Library", systemImage: "photo.stack.fill")
                }
                .badge(photoManager.photos.count)

            SettingsView()
                .environmentObject(settings)
                .environmentObject(photoManager)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(.blue)
    }
}

#Preview {
    MainTabView()
}
