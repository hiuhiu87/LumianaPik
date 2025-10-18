//
//  PosePoint.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import Vision

struct PosePoint {

    let name: VNHumanBodyPoseObservation.JointName

    let normalized: CGPoint

    let confidence: Float

}
