//
//  SettingsView.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var photoManager: PhotoManager
    @State private var showClearDataAlert = false

    var body: some View {
        NavigationView {
            List {
                // Display Settings
                Section {
                    Toggle(isOn: $settings.showGrid) {
                        Label("Show Grid", systemImage: "grid")
                    }

                    Toggle(isOn: $settings.showSkeleton) {
                        Label("Show Skeleton", systemImage: "figure.stand")
                    }

                    Toggle(isOn: $settings.showBoundingBox) {
                        Label(
                            "Show Bounding Box",
                            systemImage: "rectangle.dashed"
                        )
                    }

                    Toggle(isOn: $settings.showTips) {
                        Label("Show Tips", systemImage: "lightbulb")
                    }
                } header: {
                    Text("Display")
                } footer: {
                    Text("Customize what you see during pose detection")
                }

                // Feedback Settings
                Section {
                    Toggle(isOn: $settings.captureSound) {
                        Label("Capture Sound", systemImage: "speaker.wave.2")
                    }

                    Toggle(isOn: $settings.hapticFeedback) {
                        Label("Haptic Feedback", systemImage: "hand.tap")
                    }
                } header: {
                    Text("Feedback")
                } footer: {
                    Text("Enable sound and haptic feedback for actions")
                }

                // Storage
                Section {
                    HStack {
                        Label("Stored Photos", systemImage: "photo.stack")
                        Spacer()
                        Text("\(photoManager.photos.count)")
                            .foregroundColor(.secondary)
                    }

                    Button(role: .destructive) {
                        showClearDataAlert = true
                    } label: {
                        Label("Clear All Photos", systemImage: "trash")
                            .foregroundColor(.red)
                    }
                } header: {
                    Text("Storage")
                } footer: {
                    Text("Manage your stored photos and data")
                }

                // About
                Section {
                    HStack {
                        Label("Version", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    Link(
                        destination: URL(string: "https://github.com/hiuhiu87")!
                    ) {
                        Label(
                            "GitHub Repository",
                            systemImage: "arrow.up.forward.square"
                        );
                    }

                    Link(
                        destination: URL(
                            string: "mailto:minhhieu87.dev@gmail.com"
                        )!
                    ) {
                        Label("Contact Support", systemImage: "envelope")
                    }
                } header: {
                    Text("About")
                }

                // App Info
                Section {
                    VStack(alignment: .center, spacing: 12) {
                        Image(systemName: "figure.walk.motion")
                            .font(.system(size: 50))
                            .foregroundColor(.accentColor)

                        Text("Lumina")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("AI-Powered Pose Guidance")
                            .font(.caption)
                            .foregroundColor(.secondary)

                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                }
                .listRowBackground(Color.clear)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Clear All Photos", isPresented: $showClearDataAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear All", role: .destructive) {
                    photoManager.photos.removeAll()
                }
            } message: {
                Text(
                    "Are you sure you want to delete all \(photoManager.photos.count) photos? This action cannot be undone."
                )
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppSettings())
        .environmentObject(PhotoManager())
}
