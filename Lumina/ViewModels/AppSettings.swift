//
//  AppSettings.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

internal import Combine
import Foundation

class AppSettings: ObservableObject {
    @Published var showGrid: Bool {
        didSet {
            UserDefaults.standard.set(showGrid, forKey: "showGrid")
        }
    }

    @Published var showTips: Bool {
        didSet {
            UserDefaults.standard.set(showTips, forKey: "showTips")
        }
    }

    @Published var showSkeleton: Bool {
        didSet {
            UserDefaults.standard.set(showSkeleton, forKey: "showSkeleton")
        }
    }

    @Published var showBoundingBox: Bool {
        didSet {
            UserDefaults.standard.set(
                showBoundingBox,
                forKey: "showBoundingBox"
            )
        }
    }

    @Published var captureSound: Bool {
        didSet {
            UserDefaults.standard.set(captureSound, forKey: "captureSound")
        }
    }

    @Published var hapticFeedback: Bool {
        didSet {
            UserDefaults.standard.set(hapticFeedback, forKey: "hapticFeedback")
        }
    }

    init() {
        self.showGrid =
            UserDefaults.standard.object(forKey: "showGrid") as? Bool ?? true
        self.showTips =
            UserDefaults.standard.object(forKey: "showTips") as? Bool ?? true
        self.showSkeleton =
            UserDefaults.standard.object(forKey: "showSkeleton") as? Bool
            ?? true
        self.showBoundingBox =
            UserDefaults.standard.object(forKey: "showBoundingBox") as? Bool
            ?? true
        self.captureSound =
            UserDefaults.standard.object(forKey: "captureSound") as? Bool
            ?? true
        self.hapticFeedback =
            UserDefaults.standard.object(forKey: "hapticFeedback") as? Bool
            ?? true
    }
}
