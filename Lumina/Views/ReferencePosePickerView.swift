//
//  ReferencePosePickerView.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import PhotosUI
import SwiftUI

struct ReferencePosePickerView: View {
    @ObservedObject var poseManager: ReferencePoseManager
    @State private var selectedItem: PhotosPickerItem?
    @State private var showPreview = false

    var body: some View {
        HStack(spacing: 12) {
            // Photo picker button
            PhotosPicker(selection: $selectedItem, matching: .images) {
                HStack(spacing: 8) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 16, weight: .semibold))

                    Text(
                        poseManager.referencePose == nil
                            ? "Upload Pose" : "Change Pose"
                    )
                    .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(Color.blue.opacity(0.8))
                )
            }
            .onChange(of: selectedItem) { preItem, newItem in
                Task {
                    await poseManager.loadReferencePose(from: newItem)
                }
            }

            // Toggle visibility button
            if poseManager.referencePose != nil {
                Button(action: {
                    poseManager.toggleReferencePose()
                }) {
                    Image(
                        systemName: poseManager.showReferencePose
                            ? "eye.fill" : "eye.slash.fill"
                    )
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(
                        Circle()
                            .fill(
                                poseManager.showReferencePose
                                    ? Color.green.opacity(0.8)
                                    : Color.white.opacity(0.2)
                            )
                    )
                }

                // Preview button
                Button(action: {
                    showPreview = true
                }) {
                    Image(systemName: "photo")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 38, height: 38)
                        .background(
                            Circle()
                                .fill(Color.white.opacity(0.2))
                        )
                }

                // Clear button
                Button(action: {
                    poseManager.clearReferencePose()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 38, height: 38)
                        .background(
                            Circle()
                                .fill(Color.red.opacity(0.8))
                        )
                }
            }
        }
        .sheet(isPresented: $showPreview) {
            if let referencePose = poseManager.referencePose {
                ReferencePosePreviewView(referencePose: referencePose)
            }
        }
        .overlay {
            if poseManager.isLoading {
                ProgressView()
                    .tint(.white)
                    .padding()
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(10)
            }
        }
    }
}

struct ReferencePosePreviewView: View {
    let referencePose: ReferencePose
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()

                GeometryReader { geo in
                    ZStack {
                        // Dimmed / blurred original for context
                        Image(uiImage: referencePose.image)
                            .resizable()
                            .frame(
                                width: geo.size.width,
                                height: geo.size.height
                            )
                            .blur(
                                radius: referencePose.personImage == nil
                                    ? 0 : 18
                            )
                            .opacity(
                                referencePose.personImage == nil ? 1 : 0.35
                            )
                            .clipped()

                        // Pose overlay with cutout + skeleton
                        PoseOverlay(
                            points: [],
                            bbox: .zero,
                            showGrid: false,
                            referencePose: referencePose,
                            showReferencePose: true
                        )
                        .frame(
                            width: geo.size.width,
                            height: geo.size.height
                        )
                    }
                }
            }
            .navigationTitle("Reference Pose")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
    }
}
