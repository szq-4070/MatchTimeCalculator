import Foundation
import SwiftUI

enum MotionPreset: String, CaseIterable, Identifiable, Codable {
    case restrained
    case energetic

    var id: String { rawValue }

    var title: String {
        switch self {
        case .restrained: return "流畅克制"
        case .energetic: return "高动感"
        }
    }

    var subtitle: String {
        switch self {
        case .restrained: return "快速、稳定、专注比赛"
        case .energetic: return "更有弹性，适合演示和现场"
        }
    }
}

@Observable
final class MotionManager {
    var preset: MotionPreset {
        didSet {
            UserDefaults.standard.set(preset.rawValue, forKey: AppSettings.motionPreset)
        }
    }

    init() {
        let stored = UserDefaults.standard.string(forKey: AppSettings.motionPreset) ?? MotionPreset.restrained.rawValue
        preset = MotionPreset(rawValue: stored) ?? .restrained
    }

    func standard(reduceMotion: Bool) -> Animation {
        if reduceMotion { return .easeOut(duration: 0.16) }
        return preset == .energetic
            ? .spring(response: 0.38, dampingFraction: 0.82)
            : .spring(response: 0.30, dampingFraction: 1.0)
    }

    func quick(reduceMotion: Bool) -> Animation {
        if reduceMotion { return .easeOut(duration: 0.12) }
        return preset == .energetic
            ? .spring(response: 0.24, dampingFraction: 0.85)
            : .spring(response: 0.18, dampingFraction: 1.0)
    }

    func sheet(reduceMotion: Bool) -> Animation {
        if reduceMotion { return .easeOut(duration: 0.18) }
        return preset == .energetic
            ? .spring(response: 0.40, dampingFraction: 0.78)
            : .spring(response: 0.32, dampingFraction: 0.92)
    }
}
