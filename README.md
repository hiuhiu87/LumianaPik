# Lumina

A pose guidance app built with SwiftUI and vision technology.

## Features

- Real-time camera preview
- Pose estimation and analysis
- Live guidance for pose correction
- Photo capture and library management
- Reference pose picker
- Settings customization

## Requirements

- iOS 17+
- Xcode 15+
- Swift 5.9+

## Getting Started

1. Clone the repository
2. Open `Lumina.xcodeproj` in Xcode
3. Select a target device or simulator
4. Build and run

## Project Structure

- `App/` - Main app entry point
- `Models/` - Data models (CapturedPhoto, PosePoint, ReferencePose)
- `Services/` - Business logic (PoseEstimator, PoseAdvisor, PoseExtractor)
- `ViewModels/` - State management (CameraManager, PhotoManager, PoseState)
- `Views/` - UI components
