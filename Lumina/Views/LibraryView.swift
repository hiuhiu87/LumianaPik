//
//  LibraryView.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var photoManager: PhotoManager
    @State private var selectedPhoto: CapturedPhoto?
    @State private var showDeleteAlert = false
    @State private var photoToDelete: CapturedPhoto?
    
    let columns = [
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                if photoManager.photos.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 2) {
                            ForEach(photoManager.photos) { photo in
                                photoThumbnail(photo)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !photoManager.photos.isEmpty {
                        Text("\(photoManager.photos.count) photos")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .sheet(item: $selectedPhoto) { photo in
                PhotoDetailView(photo: photo)
                    .environmentObject(photoManager)
            }
            .alert("Delete Photo", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    if let photo = photoToDelete {
                        withAnimation {
                            photoManager.deletePhoto(photo)
                        }
                    }
                }
            } message: {
                Text("Are you sure you want to delete this photo?")
            }
        }
    }
    
    private func photoThumbnail(_ photo: CapturedPhoto) -> some View {
        Group {
            if let image = photo.image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: UIScreen.main.bounds.width / 3 - 2, height: UIScreen.main.bounds.width / 3 - 2)
                    .clipped()
                    .onTapGesture {
                        selectedPhoto = photo
                    }
                    .contextMenu {
                        Button(role: .destructive) {
                            photoToDelete = photo
                            showDeleteAlert = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        
                        Button {
                            sharePhoto(photo)
                        } label: {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                    }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 80))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("No Photos Yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("Captured photos will appear here")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    private func sharePhoto(_ photo: CapturedPhoto) {
        guard let image = photo.image else { return }
        let av = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(av, animated: true)
        }
    }
}

struct PhotoDetailView: View {
    let photo: CapturedPhoto
    @EnvironmentObject var photoManager: PhotoManager
    @Environment(\.dismiss) var dismiss
    @State private var notes: String
    @State private var showDeleteAlert = false
    
    init(photo: CapturedPhoto) {
        self.photo = photo
        _notes = State(initialValue: photo.notes)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if let image = photo.image {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .cornerRadius(12)
                            .shadow(radius: 5)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundColor(.secondary)
                            Text(photo.timestamp.formatted(date: .long, time: .shortened))
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Notes")
                                .font(.headline)
                            
                            TextEditor(text: $notes)
                                .frame(minHeight: 100)
                                .padding(8)
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                                .onChange(of: notes) { _, newValue in
                                    photoManager.updateNotes(for: photo, notes: newValue)
                                }
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("Photo Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            sharePhoto()
                        } label: {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                        
                        Button(role: .destructive) {
                            showDeleteAlert = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .alert("Delete Photo", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    photoManager.deletePhoto(photo)
                    dismiss()
                }
            } message: {
                Text("Are you sure you want to delete this photo?")
            }
        }
    }
    
    private func sharePhoto() {
        guard let image = photo.image else { return }
        let av = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController?.presentedViewController ?? window.rootViewController {
            rootVC.present(av, animated: true)
        }
    }
}

#Preview {
    LibraryView()
        .environmentObject(PhotoManager())
}
