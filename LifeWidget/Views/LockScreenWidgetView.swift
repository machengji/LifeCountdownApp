import SwiftUI
import WidgetKit

/// 锁屏与待机显示小组件 (AccessoryWidget) · 极简清晰版
struct LockScreenWidgetView: View {
    let snapshot: LifeProgressSnapshot
    let quote: PhilosophyQuote
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                ProgressView(
                    value: snapshot.lifeProgressRatio,
                    total: 1.0
                ) {
                    Image(systemName: "hourglass")
                } currentValueLabel: {
                    Text("\(Int(snapshot.lifeProgressRatio * 100))%")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                }
                .progressViewStyle(.circular)
            }
            
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 4) {
                    Image(systemName: "hourglass")
                        .font(.system(size: 10, weight: .bold))
                    Text("余生 \(snapshot.remainingLifeDays) 天")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                }
                
                if let togetherDays = snapshot.togetherDays {
                    Text("相伴 \(togetherDays) 天 · 已过 \(String(format: "%.1f%%", snapshot.lifeProgressRatio * 100))")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                } else {
                    Text("已过 \(String(format: "%.1f%%", snapshot.lifeProgressRatio * 100)) · 目标 \(snapshot.targetAge) 岁")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Text(quote.shortContent)
                    .font(.system(size: 10))
                    .lineLimit(1)
                    .foregroundColor(.secondary)
            }
            
        case .accessoryInline:
            HStack(spacing: 4) {
                Image(systemName: "hourglass")
                Text("余生 \(snapshot.remainingLifeDays) 天 · \(Int(snapshot.lifeProgressRatio * 100))%")
            }
            
        default:
            Text("余生 \(snapshot.remainingLifeDays) 天")
        }
    }
}
