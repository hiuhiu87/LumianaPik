//
//  ReferencePoseManager.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import SwiftUI
import PhotosUI
internal import Combine

@MainActor
final class ReferencePoseManager: ObservableObject {
    @Published var referencePose: ReferencePose?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showReferencePose = false
    
    private let extractor = PoseExtractor()
    
    func loadReferencePose(from imageItem: PhotosPickerItem?) async {
        guard let imageItem = imageItem else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            guard let data = try await imageItem.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                isLoading = false
                errorMessage = "Không thể tải ảnh"
                return
            }
            
            if let result = try await extractor.extractPose(from: image) {
                referencePose = ReferencePose(
                    image: image,
                    personImage: result.personImage,
                    points: result.points,
                    bbox: result.bbox
                )
                showReferencePose = true
            } else {
                errorMessage = "Không tìm thấy người trong ảnh. Vui lòng chọn ảnh khác."
            }
        } catch {
            errorMessage = "Lỗi khi xử lý ảnh: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func clearReferencePose() {
        withAnimation {
            referencePose = nil
            showReferencePose = false
        }
    }
    
    func toggleReferencePose() {
        withAnimation {
            showReferencePose.toggle()
        }
    }
}
