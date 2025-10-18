//
//  PhotoManager.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

internal import Combine
import Foundation
import UIKit

class PhotoManager: ObservableObject {
    @Published var photos: [CapturedPhoto] = []

    private let photosKey = "saved_photos"

    init() {
        loadPhotos()
    }

    func savePhoto(_ image: UIImage, notes: String = "") {
        let photo = CapturedPhoto(image: image, notes: notes)
        photos.insert(photo, at: 0)
        savePhotos()
    }

    func deletePhoto(_ photo: CapturedPhoto) {
        photos.removeAll { $0.id == photo.id }
        savePhotos()
    }

    func updateNotes(for photo: CapturedPhoto, notes: String) {
        if let index = photos.firstIndex(where: { $0.id == photo.id }) {
            var updatedPhoto = photo
            updatedPhoto.notes = notes
            photos[index] = updatedPhoto
            savePhotos()
        }
    }

    private func savePhotos() {
        if let encoded = try? JSONEncoder().encode(photos) {
            UserDefaults.standard.set(encoded, forKey: photosKey)
        }
    }

    private func loadPhotos() {
        if let data = UserDefaults.standard.data(forKey: photosKey),
            let decoded = try? JSONDecoder().decode(
                [CapturedPhoto].self,
                from: data
            )
        {
            photos = decoded
        }
    }
}
