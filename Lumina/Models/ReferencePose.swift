//
//  ReferencePose.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import UIKit
internal import CoreGraphics

struct ReferencePose: Identifiable {
    let id = UUID()
    let image: UIImage
    let personImage: UIImage?
    let points: [PosePoint]
    let bbox: CGRect
    let createdAt: Date
    
    init(image: UIImage, personImage: UIImage?, points: [PosePoint], bbox: CGRect) {
        self.image = image
        self.personImage = personImage
        self.points = points
        self.bbox = bbox
        self.createdAt = Date()
    }
}
