import SwiftUI
import WidgetKit

/// 桌面小号小组件 (SystemSmall 2x2) · iOS 26/27 Liquid Glass 极简通透版
struct SmallWidgetView: View {
    let snapshot: LifeProgressSnapshot
    var theme: AppThemeStyle = .starlight
    var customCountdowns: [CustomCountdownEvent] = []
    
    private var pinnedCountdown: CustomCountdownEvent? {
        customCountdowns.first(where: { $0.isPinned }) ?? customCountdowns.first
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 顶部：开启相伴时以爱心 + 周年角标置顶；否则展示人生进度百分比
            HStack {
                if snapshot.togetherDays != nil {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.48, blue: 0.68))
                    
                    Spacer()
                    
                    Text("第\(snapshot.nextAnniversaryYear ?? 1)年")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .monospacedDigit()
                        .kerning(0.25)
                        .foregroundColor(.white.opacity(0.92))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .widgetGlassCapsule(tint: theme.primaryGlow.opacity(0.24))
                } else {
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
            }
            
            Spacer(minLength: 10)
            
            // 核心视觉锚点：开启相伴时「在一起多久」占 C 位，否则展示余生天数
            if let togetherDays = snapshot.togetherDays {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text("\(togetherDays)")
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .kerning(-1.2)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, Color(red: 1.0, green: 0.56, blue: 0.74)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .minimumScaleFactor(0.65)
                            .lineLimit(1)
                        
                        Text("天")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 1.0, green: 0.48, blue: 0.68))
                    }
                    
                    Text("与\(snapshot.partnerName)在一起")
                        .font(.system(size: 10, weight: .medium))
                        .kerning(0.25)
                        .foregroundColor(.white.opacity(0.72))
                        .lineLimit(1)
                }
            } else {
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
            }
            
            Spacer(minLength: 10)
            
            // 底部：优先展示置顶自定义倒计时；否则展示周年倒计时或年度剩余
            if let pinned = pinnedCountdown {
                HStack(spacing: 5) {
                    Image(systemName: pinned.icon)
                        .font(.system(size: 9.5))
                        .foregroundColor(theme.accentColor)
                    Text(pinned.title)
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.92))
                        .lineLimit(1)
                    Spacer(minLength: 2)
                    Text(pinned.dayDelta(asOf: snapshot.currentDate) == 0 ? "今天" : "\(pinned.statusPrefix(asOf: snapshot.currentDate))\(pinned.absoluteDays(asOf: snapshot.currentDate))天")
                        .font(.system(size: 9.5, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(theme.accentColor)
                        .lineLimit(1)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5.5)
                .widgetGlassCapsule(tint: theme.glassTint)
            } else if snapshot.togetherDays != nil {
                HStack(spacing: 5) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 9.5))
                        .foregroundColor(theme.primaryGlow)
                    Text("\(snapshot.nextAnniversaryYear ?? 1)周年剩 \(snapshot.daysUntilNextAnniversary ?? 0) 天")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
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
