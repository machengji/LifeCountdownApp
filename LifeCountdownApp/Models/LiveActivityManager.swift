import Foundation
import ActivityKit
import Combine

/// 灵动岛实时活动生命周期管理器
@MainActor
final class LiveActivityManager: ObservableObject {
    static let shared = LiveActivityManager()
    
    @Published private(set) var isRunning: Bool = false
    @Published private(set) var lastStatusMessage: String? = nil
    
    private init() {
        refreshRunningState()
    }
    
    func refreshRunningState() {
        isRunning = !Activity<LifeLiveActivityAttributes>.activities.isEmpty
    }
    
    /// 开启或刷新灵动岛实时活动
    func startOrUpdate(snapshot: LifeProgressSnapshot, quote: PhilosophyQuote, userName: String) {
        let authInfo = ActivityAuthorizationInfo()
        guard authInfo.areActivitiesEnabled else {
            isRunning = false
            lastStatusMessage = "系统未开启实时活动权限，请在「设置 → 人生倒计时 → 实时活动」中允许。"
            return
        }
        
        let state = LifeLiveActivityAttributes.ContentState(
            remainingLifeDays: snapshot.remainingLifeDays,
            lifeProgressPercent: String(format: "%.2f%%", snapshot.lifeProgressRatio * 100),
            dayRemainingHours: snapshot.dayRemainingHours,
            dayRemainingMinutes: snapshot.dayRemainingMinutes,
            dayProgressRatio: snapshot.dayProgressRatio,
            togetherDays: snapshot.togetherDays,
            partnerName: snapshot.partnerName,
            quoteShort: quote.shortContent
        )
        
        let existing = Activity<LifeLiveActivityAttributes>.activities
        if !existing.isEmpty {
            Task {
                for activity in existing {
                    let content = ActivityContent(state: state, staleDate: Date().addingTimeInterval(3600))
                    await activity.update(content)
                }
                self.isRunning = true
                self.lastStatusMessage = "灵动岛实时活动已同步最新进度"
            }
            return
        }
        
        let attributes = LifeLiveActivityAttributes(
            userName: userName,
            targetAge: snapshot.targetAge
        )
        let content = ActivityContent(state: state, staleDate: Date().addingTimeInterval(3600))
        
        do {
            _ = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            isRunning = true
            lastStatusMessage = "灵动岛实时活动已开启"
        } catch {
            isRunning = false
            lastStatusMessage = "开启灵动岛失败：\(error.localizedDescription)"
        }
    }
    
    /// 关闭全部灵动岛实时活动
    func endAll() {
        let existing = Activity<LifeLiveActivityAttributes>.activities
        guard !existing.isEmpty else {
            isRunning = false
            lastStatusMessage = "当前没有运行中的灵动岛活动"
            return
        }
        
        Task {
            for activity in existing {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            self.isRunning = false
            self.lastStatusMessage = "灵动岛实时活动已关闭"
        }
    }
}
