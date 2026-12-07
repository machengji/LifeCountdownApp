import Foundation
import AppIntents

/// Siri 语音查询人生倒计时进度
struct QueryLifeCountdownIntent: AppIntent {
    static var title: LocalizedStringResource = "查询人生倒计时"
    static var description = IntentDescription("通过 Siri 或快捷指令查询当前人生已走过比例、剩余天数与今日剩余时间。")
    static var openAppWhenRun: Bool = false
    
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let now = Date()
        let snapshot = SharedSnapshotReader.loadCurrentSnapshot(asOf: now)
        let percent = String(format: "%.2f", snapshot.lifeProgressRatio * 100)
        let quote = PhilosophyQuoteRepository.todayQuote(for: now)
        
        let speech = "你已经走过人生的 \(percent)%，累计 \(snapshot.passedLifeDays) 天。距离 \(snapshot.targetAge) 岁目标还剩 \(snapshot.remainingLifeDays) 天，今天还剩 \(snapshot.dayRemainingHours) 小时 \(snapshot.dayRemainingMinutes) 分钟。今日随想：\(quote.shortContent)"
        return .result(dialog: IntentDialog(stringLiteral: speech))
    }
}

/// Siri 语音查询相伴时光与周年倒计时
struct QueryTogetherDaysIntent: AppIntent {
    static var title: LocalizedStringResource = "查询相伴时光"
    static var description = IntentDescription("通过 Siri 查询已相伴天数、下一周年倒计时与余生陪伴天数。")
    static var openAppWhenRun: Bool = false
    
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let snapshot = SharedSnapshotReader.loadCurrentSnapshot(asOf: Date())
        guard let togetherDays = snapshot.togetherDays else {
            return .result(dialog: "当前尚未开启相伴时光记录，请先在人生倒计时 App 的设置中开启并填写起始日期。")
        }
        
        let nextYear = snapshot.nextAnniversaryYear ?? 1
        let untilDays = snapshot.daysUntilNextAnniversary ?? 0
        let remainingTogether = snapshot.togetherRemainingDays ?? snapshot.remainingLifeDays
        let speech = "你和\(snapshot.partnerName)已经相伴 \(togetherDays) 天，距离第 \(nextYear) 周年纪念日还有 \(untilDays) 天，按当前规划还可携手同行约 \(remainingTogether) 天。"
        return .result(dialog: IntentDialog(stringLiteral: speech))
    }
}

/// 快捷指令触发开启或刷新灵动岛实时活动
struct StartLifeLiveActivityIntent: AppIntent {
    static var title: LocalizedStringResource = "刷新灵动岛倒计时"
    static var description = IntentDescription("打开应用并刷新灵动岛与锁屏实时活动进度。")
    static var openAppWhenRun: Bool = true
    
    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let now = Date()
        let settings = AppSettings.shared
        let snapshot = LifeCalculator.calculate(
            birthDate: settings.birthDate,
            targetAge: settings.targetAge,
            isTogetherEnabled: settings.isTogetherEnabled,
            togetherDate: settings.togetherDate,
            partnerName: settings.partnerName,
            asOf: now
        )
        let quote = PhilosophyQuoteRepository.todayQuote(for: now)
        LiveActivityManager.shared.startOrUpdate(snapshot: snapshot, quote: quote, userName: settings.userName)
        return .result(dialog: IntentDialog(stringLiteral: LiveActivityManager.shared.lastStatusMessage ?? "已请求刷新灵动岛实时活动。"))
    }
}

/// 注册原生 Siri 语音短语（无需手动配置即可直接唤醒）
struct LifeCountdownShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: QueryLifeCountdownIntent(),
            phrases: [
                "在\(.applicationName)查询人生进度",
                "用\(.applicationName)看看我还剩多少天",
                "查看\(.applicationName)进度"
            ],
            shortTitle: "人生倒计时",
            systemImageName: "hourglass"
        )
        
        AppShortcut(
            intent: QueryTogetherDaysIntent(),
            phrases: [
                "在\(.applicationName)查询相伴时光",
                "用\(.applicationName)看看在一起多少天",
                "查看\(.applicationName)相伴天数"
            ],
            shortTitle: "相伴时光",
            systemImageName: "heart.fill"
        )
        
        AppShortcut(
            intent: StartLifeLiveActivityIntent(),
            phrases: [
                "在\(.applicationName)开启灵动岛",
                "用\(.applicationName)刷新实时活动"
            ],
            shortTitle: "开启灵动岛",
            systemImageName: "sparkles"
        )
    }
}
