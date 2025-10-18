//
//  PoseEstimator.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import AVFoundation
import Vision

actor PoseEstimator {

    private let request = VNDetectHumanBodyPoseRequest()

    func process(sampleBuffer: CMSampleBuffer) async throws -> (
        points: [PosePoint], bbox: CGRect
    ) {
        guard let pixel = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return ([], .zero)
        }
        let handler = VNImageRequestHandler(
            cvPixelBuffer: pixel,
            orientation: .up,
            options: [:]
        )
        try handler.perform([request])

        guard let obs = request.results?.first as? VNHumanBodyPoseObservation
        else {
            return ([], .zero)
        }

        let all = try obs.recognizedPoints(.all)
        let filtered: [PosePoint] = all.compactMap { (key, pt) in
            guard pt.confidence > 0.3 else { return nil }
            return PosePoint(
                name: VNHumanBodyPoseObservation.JointName(
                    rawValue: key.rawValue
                ),
                normalized: CGPoint(x: pt.location.x, y: 1 - pt.location.y),
                confidence: pt.confidence
            )
        }

        // BBox từ các điểm
        if filtered.isEmpty { return ([], .zero) }
        let xs = filtered.map { $0.normalized.x }
        let ys = filtered.map { $0.normalized.y }
        let minX = xs.min()!
        let maxX = xs.max()!
        let minY = ys.min()!
        let maxY = ys.max()!
        let bbox = CGRect(
            x: minX,
            y: minY,
            width: maxX - minX,
            height: maxY - minY
        )

        return (filtered, bbox)
    }
}
