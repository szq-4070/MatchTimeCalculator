import Foundation
import UserNotifications

struct NotificationService {
    func requestAuthorizationIfNeeded(completion: @escaping (Bool) -> Void) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                completion(true)
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                    completion(granted)
                }
            default:
                completion(false)
            }
        }
    }

    func schedule(matchID: UUID, controller: MatchController) {
        cancel(matchID: matchID)
        guard controller.isRunning, !controller.isPaused, !controller.isMatchEnded else { return }

        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else { return }
            let remaining = controller.remainingTime
            let teamLine = "\(controller.team(for: .home)?.name ?? "主队") \(controller.team(for: .home)?.score ?? 0) : \(controller.team(for: .away)?.score ?? 0) \(controller.team(for: .away)?.name ?? "客队")"
            let alerts: [(identifier: String, interval: TimeInterval, title: String)] = [
                ("seconds-10", remaining - 10, "还剩 10 秒"),
                ("seconds-5", remaining - 5, "还剩 5 秒"),
                ("period-end", remaining, "本局时间到")
            ]

            for alert in alerts where alert.interval > 0.05 {
                let content = UNMutableNotificationContent()
                content.title = alert.title
                content.body = "\(controller.currentPeriod.title) · \(teamLine)"
                content.sound = .default
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: alert.interval, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "\(matchID.uuidString).\(alert.identifier)",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }
        }
    }

    func cancel(matchID: UUID) {
        let identifiers = [
            "\(matchID.uuidString).seconds-10",
            "\(matchID.uuidString).seconds-5",
            "\(matchID.uuidString).period-end"
        ]
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }
}
