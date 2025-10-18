//
//  LiveGuidanceView.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import AVFoundation
import SwiftUI
import Vision

struct LiveGuidanceView: View {

    @StateObject private var camera = CameraManager()
    @StateObject private var poseState = PoseState()
    @StateObject private var referencePoseManager = ReferencePoseManager()

    private let estimator = PoseEstimator()

    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var photoManager: PhotoManager

    @State private var isDetecting = false
    @State private var showCaptureFlash = false

    var body: some View {
        ZStack {
            // Camera background
            CameraPreview(manager: camera)
                .ignoresSafeArea()

            // Pose overlay with settings
            PoseOverlay(
                points: settings.showSkeleton ? poseState.points : [],
                bbox: settings.showBoundingBox ? poseState.personBBox : .zero,
                showGrid: settings.showGrid,
                referencePose: referencePoseManager.referencePose,
                showReferencePose: referencePoseManager.showReferencePose
            )

            // White flash effect
            if showCaptureFlash {
                Color.white
                    .ignoresSafeArea()
                    .transition(.opacity)
            }

            // UI Overlay
            VStack(spacing: 0) {
                // Top header
                headerView
                    .padding(.horizontal, 20)

                // Tips bar below header (more natural position)
                if settings.showTips {
                    TipsBar(tips: poseState.tips)
                        .padding(.top, 12)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                // Reference pose picker
                ReferencePosePickerView(poseManager: referencePoseManager)
                    .padding(.top, 12)
                    .padding(.horizontal, 20)

                // Error message
                if let errorMessage = referencePoseManager.errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .multilineTextAlignment(.center)
                }

                Spacer()

                // Detection status indicator
                if isDetecting && !poseState.points.isEmpty {
                    detectionStatusView
                        .padding(.bottom, 16)
                }

                // Capture button at bottom
                CaptureButton {
                    capturePhoto()
                }
//                .padding(.bottom, 50)
            }
        }
        .onAppear {
            setupCamera()
        }
    }

    private func setupCamera() {
        camera.onSampleBuffer = { buffer in
            Task {
                do {
                    isDetecting = true
                    let (pts, bbox) = try await estimator.process(
                        sampleBuffer: buffer
                    )
                    await MainActor.run {
                        poseState.points = pts
                        poseState.personBBox = bbox
                        poseState.tips = PoseAdvisor.tips(
                            from: pts,
                            bbox: bbox
                        )
                    }
                } catch {
                    isDetecting = false
                }
            }
        }

        camera.onPhotoCaptured = { image in
            photoManager.savePhoto(image)

            // Haptic feedback
            if settings.hapticFeedback {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
            }

            // Play sound
            if settings.captureSound {
                AudioServicesPlaySystemSound(1108)  // Camera shutter sound
            }
        }
    }

    private func capturePhoto() {
        // Flash effect
        withAnimation(.easeInOut(duration: 0.1)) {
            showCaptureFlash = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeInOut(duration: 0.2)) {
                showCaptureFlash = false
            }
        }

        camera.capturePhoto()
    }

    // MARK: - Header View
    private var headerView: some View {
        HStack(spacing: 12) {
            // App title
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Image(systemName: "figure.walk.motion")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .cyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    Text("Lumina")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

                Text("AI Pose Detection")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.7))
            }

            Spacer()

            // Controls row
            HStack(spacing: 10) {
                // Skeleton toggle
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        settings.showSkeleton.toggle()
                    }
                }) {
                    Image(
                        systemName: settings.showSkeleton
                            ? "figure.stand"
                            : "figure.stand.line.dotted.figure.stand"
                    )
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(
                        Circle()
                            .fill(
                                settings.showSkeleton
                                    ? Color.blue.opacity(0.8)
                                    : Color.white.opacity(0.2)
                            )
                    )
                }

                // Grid toggle button
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        settings.showGrid.toggle()
                    }
                }) {
                    Image(systemName: "grid")
                        .resizable()
                        .scaledToFit()
                        .padding(10)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial, in: Circle())
                        .clipShape(Circle())
                        .overlay {
                            if !settings.showGrid {
                                SlashShape()
                                    .stroke(
                                        .white.opacity(0.95),
                                        style: StrokeStyle(
                                            lineWidth: 3,
                                            lineCap: .round
                                        )
                                    )
                                    .padding(8)
                            }
                        }
                        .animation(.snappy, value: settings.showGrid)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
        )
    }

    // MARK: - Detection Status View
    private var detectionStatusView: some View {
        HStack(spacing: 10) {
            // Pulsing indicator
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.3))
                    .frame(width: 16, height: 16)

                Circle()
                    .fill(Color.green)
                    .frame(width: 10, height: 10)
            }

            Text("Pose Detected")
                .font(.caption)
                .fontWeight(.semibold)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    .green.opacity(0.6), .green.opacity(0.2),
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            lineWidth: 1.5
                        )
                )
                .shadow(color: .green.opacity(0.3), radius: 8, y: 4)
        )
    }
}

struct SlashShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return p
    }
}

#Preview {
    LiveGuidanceView()
        .environmentObject(AppSettings())
        .environmentObject(PhotoManager())
}
