//
//  CameraPreview.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import AVFoundation
import SwiftUI

struct CameraPreview: UIViewRepresentable {
    
    @ObservedObject var manager: CameraManager
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let layer = AVCaptureVideoPreviewLayer(session: manager.session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = UIScreen.main.bounds
        view.layer.addSublayer(layer)
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {}
    
}
