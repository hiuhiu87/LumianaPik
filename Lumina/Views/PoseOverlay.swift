//
//  PoseOverlay.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import SwiftUI
import Vision

struct PoseOverlay: View {
    let points: [PosePoint]
    let bbox: CGRect
    var showGrid: Bool = true
    var referencePose: ReferencePose? = nil
    var showReferencePose: Bool = true

    private let links:
        [(
            VNHumanBodyPoseObservation.JointName,
            VNHumanBodyPoseObservation.JointName
        )] = [
            (.leftShoulder, .rightShoulder),
            (.leftShoulder, .leftElbow), (.leftElbow, .leftWrist),
            (.rightShoulder, .rightElbow), (.rightElbow, .rightWrist),
            (.leftHip, .rightHip),
            (.leftShoulder, .leftHip), (.rightShoulder, .rightHip),
            (.leftHip, .leftKnee), (.leftKnee, .leftAnkle),
            (.rightHip, .rightKnee), (.rightKnee, .rightAnkle),
        ]

    func p(_ k: VNHumanBodyPoseObservation.JointName) -> CGPoint? {
        points.first(where: { $0.name == k })?.normalized
    }

    func refP(_ k: VNHumanBodyPoseObservation.JointName) -> CGPoint? {
        referencePose?.points.first(where: { $0.name == k })?.normalized
    }

    private func referenceRect(in canvasSize: CGSize) -> CGRect? {
        guard let image = referencePose?.image else { return nil }
        let imageSize = image.size
        guard imageSize.width > 0 && imageSize.height > 0 else { return nil }

        let widthScale = canvasSize.width / imageSize.width
        let heightScale = canvasSize.height / imageSize.height
        let scale = min(widthScale, heightScale)

        let scaledWidth = imageSize.width * scale
        let scaledHeight = imageSize.height * scale
        let originX = (canvasSize.width - scaledWidth) / 2
        let originY = (canvasSize.height - scaledHeight) / 2

        return CGRect(
            x: originX,
            y: originY,
            width: scaledWidth,
            height: scaledHeight
        )
    }

    private func mapPoint(
        _ normalized: CGPoint,
        canvasSize: CGSize,
        referenceRect: CGRect?
    ) -> CGPoint {
        if let rect = referenceRect {
            return CGPoint(
                x: rect.minX + normalized.x * rect.width,
                y: rect.minY + normalized.y * rect.height
            )
        } else {
            return CGPoint(
                x: normalized.x * canvasSize.width,
                y: normalized.y * canvasSize.height
            )
        }
    }

    private func mapRect(
        _ normalizedRect: CGRect,
        canvasSize: CGSize,
        referenceRect: CGRect?
    ) -> CGRect {
        if let rect = referenceRect {
            return CGRect(
                x: rect.minX + normalizedRect.minX * rect.width,
                y: rect.minY + normalizedRect.minY * rect.height,
                width: normalizedRect.width * rect.width,
                height: normalizedRect.height * rect.height
            )
        } else {
            return CGRect(
                x: normalizedRect.minX * canvasSize.width,
                y: normalizedRect.minY * canvasSize.height,
                width: normalizedRect.width * canvasSize.width,
                height: normalizedRect.height * canvasSize.height
            )
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let referencePose = referencePose,
                    showReferencePose,
                    let personImage = referencePose.personImage
                {
                    let rect = referenceRect(in: geo.size)
                        ?? CGRect(origin: .zero, size: geo.size)
                    Image(uiImage: personImage)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: rect.width,
                            height: rect.height
                        )
                        .position(
                            x: rect.midX,
                            y: rect.midY
                        )
                        .opacity(0.55)
                        .allowsHitTesting(false)
                }

                Canvas { ctx, size in
                    // lưới rule of thirds (với toggle)
                    if showGrid {
                        let thirdX = size.width / 3
                        let thirdY = size.height / 3
                        let grid = Path { p in
                            p.move(to: .init(x: thirdX, y: 0))
                            p.addLine(to: .init(x: thirdX, y: size.height))
                            p.move(to: .init(x: 2 * thirdX, y: 0))
                            p.addLine(to: .init(x: 2 * thirdX, y: size.height))
                            p.move(to: .init(x: 0, y: thirdY))
                            p.addLine(to: .init(x: size.width, y: thirdY))
                            p.move(to: .init(x: 0, y: 2 * thirdY))
                            p.addLine(to: .init(x: size.width, y: 2 * thirdY))
                        }
                        ctx.stroke(
                            grid,
                            with: .color(.white.opacity(0.2)),
                            style: StrokeStyle(
                                lineWidth: 1,
                                dash: [5, 5]
                            )
                        )

                        // Center crosshair
                        let centerPath = Path { p in
                            // Horizontal
                            p.move(
                                to: .init(
                                    x: size.width / 2 - 20,
                                    y: size.height / 2
                                )
                            )
                            p.addLine(
                                to: .init(
                                    x: size.width / 2 + 20,
                                    y: size.height / 2
                                )
                            )
                            // Vertical
                            p.move(
                                to: .init(
                                    x: size.width / 2,
                                    y: size.height / 2 - 20
                                )
                            )
                            p.addLine(
                                to: .init(
                                    x: size.width / 2,
                                    y: size.height / 2 + 20
                                )
                            )
                        }
                        ctx.stroke(
                            centerPath,
                            with: .color(.white.opacity(0.4)),
                            lineWidth: 2
                        )
                    }
                    
                    // Reference pose skeleton (semi-transparent ghost overlay)
                    if let referencePose = referencePose, showReferencePose {
                        let refRectContext = referenceRect(in: size)
                        // Reference pose bbox with blue tint
                        if referencePose.bbox != .zero {
                            let refRect = mapRect(
                                referencePose.bbox,
                                canvasSize: size,
                                referenceRect: refRectContext
                            )

                            ctx.stroke(
                                Path(refRect),
                                with: .color(.blue.opacity(0.4)),
                                style: StrokeStyle(
                                    lineWidth: 2,
                                    dash: [8, 4]
                                )
                            )
                        }
                        
                        // Reference pose bones (ghost lines)
                        for (a, b) in links {
                            if let pa = refP(a), let pb = refP(b) {
                                let p1 = mapPoint(
                                    pa,
                                    canvasSize: size,
                                    referenceRect: refRectContext
                                )
                                let p2 = mapPoint(
                                    pb,
                                    canvasSize: size,
                                    referenceRect: refRectContext
                                )
                                var path = Path()
                                path.move(to: p1)
                                path.addLine(to: p2)
                                
                                // Ghost glow
                                ctx.stroke(
                                    path,
                                    with: .color(.cyan.opacity(0.2)),
                                    lineWidth: 8
                                )

                                // Ghost line
                                ctx.stroke(
                                    path,
                                    with: .color(.cyan.opacity(0.6)),
                                    style: StrokeStyle(
                                        lineWidth: 3,
                                        lineCap: .round,
                                        dash: [6, 3]
                                    )
                                )
                            }
                        }
                        
                        // Reference pose joints (ghost dots)
                        for pt in referencePose.points {
                            let c = mapPoint(
                                pt.normalized,
                                canvasSize: size,
                                referenceRect: refRectContext
                            )
                        
                            // Outer glow
                            let outerDot = Path(
                                ellipseIn: CGRect(
                                    x: c.x - 5,
                                    y: c.y - 5,
                                    width: 10,
                                    height: 10
                                )
                            )
                            ctx.fill(outerDot, with: .color(.cyan.opacity(0.2)))

                            // Main dot
                            let dot = Path(
                                ellipseIn: CGRect(
                                    x: c.x - 3,
                                    y: c.y - 3,
                                    width: 6,
                                    height: 6
                                )
                            )
                            ctx.fill(dot, with: .color(.cyan.opacity(0.7)))
                        }
                    }

                    // bbox người với shadow effect
                    if bbox != .zero {
                        let r = mapRect(
                            bbox,
                            canvasSize: size,
                            referenceRect: nil
                        )
                        
                        // Shadow/glow effect
                        ctx.stroke(
                            Path(r),
                            with: .color(.green.opacity(0.3)),
                            lineWidth: 4
                        )

                        // Main border with gradient
                        let gradient = Gradient(colors: [
                            .green.opacity(0.8),
                            .cyan.opacity(0.6),
                        ])
                        ctx.stroke(
                            Path(r),
                            with: .linearGradient(
                                gradient,
                                startPoint: CGPoint(x: r.minX, y: r.minY),
                                endPoint: CGPoint(x: r.maxX, y: r.maxY)
                            ),
                            lineWidth: 2
                        )

                        // Corner accents
                        let cornerLength: CGFloat = 20
                        let cornersPath = Path { p in
                            // Top-left
                            p.move(
                                to: CGPoint(x: r.minX, y: r.minY + cornerLength)
                            )
                            p.addLine(to: CGPoint(x: r.minX, y: r.minY))
                            p.addLine(
                                to: CGPoint(x: r.minX + cornerLength, y: r.minY)
                            )

                            // Top-right
                            p.move(
                                to: CGPoint(x: r.maxX - cornerLength, y: r.minY)
                            )
                            p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
                            p.addLine(
                                to: CGPoint(x: r.maxX, y: r.minY + cornerLength)
                            )

                            // Bottom-left
                            p.move(
                                to: CGPoint(x: r.minX, y: r.maxY - cornerLength)
                            )
                            p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
                            p.addLine(
                                to: CGPoint(x: r.minX + cornerLength, y: r.maxY)
                            )

                            // Bottom-right
                            p.move(
                                to: CGPoint(x: r.maxX - cornerLength, y: r.maxY)
                            )
                            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
                            p.addLine(
                                to: CGPoint(x: r.maxX, y: r.maxY - cornerLength)
                            )
                        }
                        ctx.stroke(
                            cornersPath,
                            with: .color(.white.opacity(0.8)),
                            lineWidth: 3
                        )
                    }

                    // xương với glow effect
                    for (a, b) in links {
                        if let pa = p(a), let pb = p(b) {
                            let p1 = mapPoint(
                                pa,
                                canvasSize: size,
                                referenceRect: nil
                            )
                            let p2 = mapPoint(
                                pb,
                                canvasSize: size,
                                referenceRect: nil
                            )
                            var path = Path()
                            path.move(to: p1)
                            path.addLine(to: p2)
                            
                            // Glow effect
                            ctx.stroke(
                                path,
                                with: .color(.yellow.opacity(0.3)),
                                lineWidth: 6
                            )

                            // Main line
                            ctx.stroke(
                                path,
                                with: .color(.yellow.opacity(0.95)),
                                style: StrokeStyle(
                                    lineWidth: 3,
                                    lineCap: .round
                                )
                            )
                        }
                    }

                    // joints với enhanced styling
                    for pt in points {
                        let c = mapPoint(
                            pt.normalized,
                            canvasSize: size,
                            referenceRect: nil
                        )
                        
                        // Outer glow
                        let outerDot = Path(
                            ellipseIn: CGRect(
                                x: c.x - 6,
                                y: c.y - 6,
                                width: 12,
                                height: 12
                            )
                        )
                        ctx.fill(outerDot, with: .color(.white.opacity(0.3)))

                        // Main dot
                        let dot = Path(
                            ellipseIn: CGRect(
                                x: c.x - 4,
                                y: c.y - 4,
                                width: 8,
                                height: 8
                            )
                        )
                        ctx.fill(dot, with: .color(.orange))

                        // Inner highlight
                        let innerDot = Path(
                            ellipseIn: CGRect(
                                x: c.x - 2,
                                y: c.y - 2,
                                width: 4,
                                height: 4
                            )
                        )
                        ctx.fill(innerDot, with: .color(.white.opacity(0.8)))
                    }
                }
                .allowsHitTesting(false)
            }
        }
    }
}
