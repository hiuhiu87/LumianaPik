//
//  PoseExtractor.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import CoreImage
import ImageIO
import UIKit
import Vision

struct PoseExtractionResult {

    let points: [PosePoint]

    let bbox: CGRect

    let personImage: UIImage?

}

actor PoseExtractor {

    private let poseRequest = VNDetectHumanBodyPoseRequest()

    private let segmentationRequest: VNGeneratePersonSegmentationRequest

    private let ciContext = CIContext()

    init() {
        let request = VNGeneratePersonSegmentationRequest()
        request.qualityLevel = .balanced
        request.outputPixelFormat = kCVPixelFormatType_OneComponent8
        segmentationRequest = request
    }

    func extractPose(from image: UIImage) async throws -> PoseExtractionResult?
    {
        guard let cgImage = image.cgImage else {
            return nil
        }

        let handler = await VNImageRequestHandler(
            cgImage: cgImage,
            orientation: image.cgImageOrientation,
            options: [:]
        )

        try handler.perform([poseRequest, segmentationRequest])

        guard
            let observation = poseRequest.results?.first
                as? VNHumanBodyPoseObservation
        else {
            return nil
        }

        let allPoints = try observation.recognizedPoints(.all)

        let filtered: [PosePoint] = allPoints.compactMap { (key, point) in
            guard point.confidence > 0.3 else { return nil }
            return PosePoint(
                name: VNHumanBodyPoseObservation.JointName(
                    rawValue: key.rawValue
                ),
                normalized: CGPoint(
                    x: point.location.x,
                    y: 1 - point.location.y
                ),
                confidence: point.confidence
            )
        }

        guard !filtered.isEmpty else { return nil }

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

        var cutout: UIImage?

        if let pixelBuffer = segmentationRequest.results?.first?.pixelBuffer {
            cutout = makeCutoutImage(
                from: cgImage,
                orientation: image.imageOrientation,
                scale: image.scale,
                mask: pixelBuffer
            )
        }

        return PoseExtractionResult(
            points: filtered,
            bbox: bbox,
            personImage: cutout
        )
    }

    private func makeCutoutImage(
        from cgImage: CGImage,
        orientation: UIImage.Orientation,
        scale: CGFloat,
        mask: CVPixelBuffer
    ) -> UIImage? {
        let inputImage = CIImage(cgImage: cgImage)
        var maskImage = CIImage(cvPixelBuffer: mask)

        let inputExtent = inputImage.extent
        let maskExtent = maskImage.extent

        if maskExtent.size != inputExtent.size {
            let scaleX = inputExtent.width / max(maskExtent.width, 1)
            let scaleY = inputExtent.height / max(maskExtent.height, 1)
            let transform = CGAffineTransform(scaleX: scaleX, y: scaleY)
            maskImage = maskImage.transformed(by: transform)
        }

        maskImage =
            maskImage
            .clampedToExtent()
            .applyingFilter(
                "CIGaussianBlur",
                parameters: [kCIInputRadiusKey: 1.5]
            )
            .cropped(to: inputExtent)

        guard
            let blendFilter = CIFilter(name: "CIBlendWithMask")
        else {
            return nil
        }

        let clearBackground = CIImage(
            color: CIColor(red: 0, green: 0, blue: 0, alpha: 0)
        ).cropped(to: inputExtent)

        blendFilter.setValue(inputImage, forKey: kCIInputImageKey)
        blendFilter.setValue(
            clearBackground,
            forKey: kCIInputBackgroundImageKey
        )
        blendFilter.setValue(maskImage, forKey: kCIInputMaskImageKey)

        guard
            let outputImage = blendFilter.outputImage,
            let outputCGImage = ciContext.createCGImage(
                outputImage,
                from: outputImage.extent
            )
        else {
            return nil
        }

        return UIImage(
            cgImage: outputCGImage,
            scale: scale,
            orientation: orientation
        )
    }
}

extension UIImage {
    fileprivate var cgImageOrientation: CGImagePropertyOrientation {
        switch imageOrientation {
        case .up: return .up
        case .upMirrored: return .upMirrored
        case .down: return .down
        case .downMirrored: return .downMirrored
        case .left: return .left
        case .leftMirrored: return .leftMirrored
        case .right: return .right
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}
