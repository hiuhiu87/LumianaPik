//
//  CapturedPhoto.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import Foundation
import UIKit

struct CapturedPhoto: Identifiable, Codable {
    let id: UUID
    let timestamp: Date
    let imageData: Data
    var notes: String
    
    init(id: UUID = UUID(), timestamp: Date = Date(), image: UIImage, notes: String = "") {
        self.id = id
        self.timestamp = timestamp
        self.imageData = image.jpegData(compressionQuality: 0.8) ?? Data()
        self.notes = notes
    }
    
    var image: UIImage? {
        UIImage(data: imageData)
    }
}
