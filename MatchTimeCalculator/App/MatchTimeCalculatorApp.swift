import SwiftData
import SwiftUI

@main
struct MatchTimeCalculatorApp: App {
    @State private var themeManager = ThemeManager()
    @State private var motionManager = MotionManager()
    @State private var matchViewModel = MatchViewModel()

    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(for: MatchRecord.self, ScoreEvent.self)
        } catch {
            fatalError("无法初始化本地数据存储。")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(themeManager)
                .environment(motionManager)
                .environment(matchViewModel)
                .modelContainer(modelContainer)
                .tint(themeManager.tint)
        }
    }
}
