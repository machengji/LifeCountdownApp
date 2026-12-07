import Foundation
import ActivityKit

/// 灵动岛与锁屏实时活动属性模型（主 App 与 WidgetExtension 共享）
struct LifeLiveActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var remainingLifeDays: Int
        var lifeProgressPercent: String
        var dayRemainingHours: Int
        var dayRemainingMinutes: Int
        var dayProgressRatio: Double
        var togetherDays: Int?
        var partnerName: String
        var quoteShort: String
    }
    
    var userName: String
    var targetAge: Int
}
