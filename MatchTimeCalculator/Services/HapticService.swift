import AudioToolbox
import Foundation
import UIKit

struct HapticService {
    static func selectionChanged() {
        guard UserDefaults.standard.bool(forKey: AppSettings.hapticsEnabled) else { return }
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }

    static func lightImpact() {
        guard UserDefaults.standard.bool(forKey: AppSettings.hapticsEnabled) else { return }
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    static func success() {
        guard UserDefaults.standard.bool(forKey: AppSettings.hapticsEnabled) else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    static func warning() {
        guard UserDefaults.standard.bool(forKey: AppSettings.hapticsEnabled) else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }

    static func playMarkSound() {
        guard UserDefaults.standard.bool(forKey: AppSettings.soundEnabled) else { return }
        AudioServicesPlaySystemSound(1057)
    }

    static func playEndSound() {
        guard UserDefaults.standard.bool(forKey: AppSettings.soundEnabled) else { return }
        AudioServicesPlaySystemSound(1054)
    }
}
