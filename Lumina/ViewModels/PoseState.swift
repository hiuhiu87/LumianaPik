//
//  PoseState.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

internal import Combine
internal import CoreGraphics
import Foundation

@MainActor
final class PoseState: ObservableObject {

    @Published var points: [PosePoint] = []

    @Published var tips: [String] = []

    @Published var personBBox: CGRect = .zero  // normalized

}
