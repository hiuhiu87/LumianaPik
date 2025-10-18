//
//  PoseAdvisor.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import Vision

struct PoseAdvisor {

    static func tips(from points: [PosePoint], bbox: CGRect) -> [String] {
        // đổi kiểu tham số về JointName
        func p(_ k: VNHumanBodyPoseObservation.JointName) -> CGPoint? {
            points.first(where: { $0.name == k })?.normalized
        }

        var msgs: [String] = []
        if let ls = p(.leftShoulder), let rs = p(.rightShoulder) {
            let dy = rs.y - ls.y
            let dx = rs.x - ls.x
            let angle = abs(atan2(dy, dx)) * 180 / .pi
            if angle > 8 { msgs.append("Giữ vai ngang hơn (~\(Int(angle))°).") }
        }

        if let nose = p(.nose), let lc = p(.leftHip), let rc = p(.rightHip),
            let ls = p(.leftShoulder), let rs = p(.rightShoulder)
        {
            let midHip = CGPoint(x: (lc.x + rc.x) / 2, y: (lc.y + rc.y) / 2)
            let midShoulder = CGPoint(
                x: (ls.x + rs.x) / 2,
                y: (ls.y + rs.y) / 2
            )
            let spineAngle =
                atan2(midShoulder.y - midHip.y, midShoulder.x - midHip.x) * 180
                / .pi
            if abs(spineAngle) > 10 {
                msgs.append("Thẳng trục cơ thể hơn (~\(Int(spineAngle))°).")
            }
            if nose.y < midShoulder.y - 0.05 {
                msgs.append("Hạ cằm nhẹ để hài hoà khuôn mặt.")
            }
        }

        let center = CGPoint(x: bbox.midX, y: bbox.midY)
        if abs(center.x - 0.66) > 0.12 {
            msgs.append(
                "Xoay/di chuyển để cơ thể lệch vào 1/3 khung (tạo chiều sâu)."
            )
        }
        if bbox.minY < 0.06 {
            msgs.append("Chừa headroom phía trên (lùi lại hoặc hạ camera).")
        }

        return msgs.isEmpty ? ["Tư thế ổn! Giữ nguyên và mỉm cười."] : msgs
    }

    /// Crop đề xuất (portrait 4:5 như Instagram)
    static func suggestedCrop(
        from bbox: CGRect,
        aspect: CGSize = .init(width: 4, height: 5)
    ) -> CGRect {
        // Mở rộng bbox một chút và clamp trong [0,1]
        let pad: CGFloat = 0.08
        var r = bbox.insetBy(dx: -bbox.width * pad, dy: -bbox.height * pad)
        r.origin.x = max(0, r.origin.x)
        r.origin.y = max(0, r.origin.y)
        r.size.width = min(1 - r.origin.x, r.width)
        r.size.height = min(1 - r.origin.y, r.height)
        // Fit về tỉ lệ đích
        let targetRatio = aspect.width / aspect.height
        let current = r.width / r.height
        if current > targetRatio {
            // quá rộng → tăng chiều cao
            let newH = r.width / targetRatio
            let dy = (newH - r.height) / 2
            r = r.insetBy(dx: 0, dy: -dy)
        } else {
            // quá cao → tăng chiều rộng
            let newW = r.height * targetRatio
            let dx = (newW - r.width) / 2
            r = r.insetBy(dx: -dx, dy: 0)
        }
        // Clamp lần cuối
        r.origin.x = max(0, min(r.origin.x, 1 - r.width))
        r.origin.y = max(0, min(r.origin.y, 1 - r.height))
        return r
    }

}
