import SwiftUI
import WidgetKit

/// 桌面小号小组件 (SystemSmall 2x2) · iOS 26/27 Liquid Glass 极简通透版
struct SmallWidgetView: View {
    let snapshot: LifeProgressSnapshot
    var theme: AppThemeStyle = .starlight
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 顶部：极简标识 + 百分比玻璃微胶囊
            HStack {
                Image(systemName: "hourglass")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(theme.accentColor)
                
                Spacer()
                
                Text(String(format: "%.0f%%", snapshot.lifeProgressRatio * 100))
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .kerning(0.25)
                    .foregroundColor(.white.opacity(0.92))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .widgetGlassCapsule(tint: theme.glassTint)
            }
            
            Spacer(minLength: 10)
            
            // 核心视觉锚点：超大号高对比度余生天数
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text("\(snapshot.remainingLifeDays)")
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .kerning(-1.2)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .white.opacity(0.86)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .minimumScaleFactor(0.65)
                        .lineLimit(1)
                    
                    Text("天")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(theme.accentColor)
                }
                
                Text("余生 · 目标 \(snapshot.targetAge) 岁")
                    .font(.system(size: 10, weight: .medium))
                    .kerning(0.25)
                    .foregroundColor(.white.opacity(0.65))
            }
            
            Spacer(minLength: 10)
            
            // 底部：单一极简液态玻璃胶囊
            if let togetherDays = snapshot.togetherDays {
                HStack(spacing: 5) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 9.5))
                        .foregroundColor(theme.primaryGlow)
                    Text("相伴 \(togetherDays) 天")
                        .font(.system(size: 10.5, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .kerning(0.25)
                        .foregroundColor(.white.opacity(0.94))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5.5)
                .widgetGlassCapsule(tint: theme.primaryGlow.opacity(0.22))
            } else {
                HStack(spacing: 6) {
                    Circle()
                        .fill(theme.accentColor)
                        .frame(width: 5, height: 5)
                    Text("\(snapshot.currentYear)年剩 \(snapshot.yearRemainingDays) 天")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .kerning(0.25)
                        .foregroundColor(.white.opacity(0.92))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5.5)
                .widgetGlassCapsule(tint: theme.glassTint)
            }
        }
        .padding(14)
    }
}
