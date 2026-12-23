import SwiftUI
import WidgetKit

/// 桌面中号小组件 (SystemMedium 2x4) · iOS 26/27 Liquid Glass 极简通透版
struct MediumWidgetView: View {
    let snapshot: LifeProgressSnapshot
    let quote: PhilosophyQuote
    var theme: AppThemeStyle = .starlight
    var showQuote: Bool = true
    var nextMidnight: Date? = nil
    var customCountdowns: [CustomCountdownEvent] = []
    
    private var pinnedCountdown: CustomCountdownEvent? {
        customCountdowns.first(where: { $0.isPinned }) ?? customCountdowns.first
    }
    
    var body: some View {
        HStack(spacing: 18) {
            // 左侧：发光渐变进度环（唯一图形视觉中心）
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.10), lineWidth: 7)
                
                Circle()
                    .trim(from: 0.0, to: CGFloat(min(snapshot.lifeProgressRatio, 1.0)))
                    .stroke(
                        AngularGradient(
                            colors: [theme.secondaryGlow, theme.primaryGlow, theme.secondaryGlow],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 7, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .shadow(color: theme.primaryGlow.opacity(0.38), radius: 7)
                
                VStack(spacing: 1) {
                    Text(String(format: "%.1f%%", snapshot.lifeProgressRatio * 100))
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .kerning(-0.3)
                        .foregroundColor(.white)
                    Text("已走过")
                        .font(.system(size: 9, weight: .medium))
                        .kerning(0.25)
                        .foregroundColor(.white.opacity(0.65))
                }
            }
            .frame(width: 82, height: 82)
            
            // 右侧：开启相伴时以「在一起多久」为主视觉 C 位，否则展示余生天数
            VStack(alignment: .leading, spacing: 0) {
                if let togetherDays = snapshot.togetherDays {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 10))
                                .foregroundColor(Color(red: 1.0, green: 0.48, blue: 0.68))
                            Text("与\(snapshot.partnerName)在一起")
                                .font(.system(size: 10.5, weight: .semibold))
                                .kerning(0.25)
                                .foregroundColor(.white.opacity(0.76))
                                .lineLimit(1)
                        }
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(togetherDays)")
                                .font(.system(size: 32, weight: .heavy, design: .rounded))
                                .monospacedDigit()
                                .kerning(-1.0)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, Color(red: 1.0, green: 0.56, blue: 0.74)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Text("天")
                                .font(.system(size: 12.5, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 1.0, green: 0.48, blue: 0.68))
                        }
                    }
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("余生尚存")
                            .font(.system(size: 10.5, weight: .medium))
                            .kerning(0.25)
                            .foregroundColor(.white.opacity(0.66))
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(snapshot.remainingLifeDays)")
                                .font(.system(size: 32, weight: .heavy, design: .rounded))
                                .monospacedDigit()
                                .kerning(-1.0)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, .white.opacity(0.86)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Text("天")
                                .font(.system(size: 12.5, weight: .bold, design: .rounded))
                                .foregroundColor(theme.accentColor)
                        }
                    }
                }
                
                Spacer(minLength: 8)
                
                // 核心胶囊：若有置顶自定义倒计时优先展示，否则展示周年 / 余生信息
                if let pinned = pinnedCountdown {
                    HStack(spacing: 6) {
                        Image(systemName: pinned.icon)
                            .font(.system(size: 10))
                            .foregroundColor(theme.accentColor)
                        Text(pinned.title)
                            .font(.system(size: 10.5, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.94))
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        Text(pinned.dayDelta(asOf: snapshot.currentDate) == 0 ? "今天" : "\(pinned.statusPrefix(asOf: snapshot.currentDate))\(pinned.absoluteDays(asOf: snapshot.currentDate))天")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundColor(theme.accentColor)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .widgetGlassCapsule(tint: theme.glassTint)
                } else if snapshot.togetherDays != nil {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 9.5))
                            .foregroundColor(theme.primaryGlow)
                        Text("\(snapshot.nextAnniversaryYear ?? 1)周年剩 \(snapshot.daysUntilNextAnniversary ?? 0) 天")
                            .font(.system(size: 10.5, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundColor(.white.opacity(0.94))
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        Text("余生 \(snapshot.remainingLifeDays)天")
                            .font(.system(size: 9.5, weight: .medium))
                            .monospacedDigit()
                            .foregroundColor(.white.opacity(0.70))
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .widgetGlassCapsule(tint: theme.primaryGlow.opacity(0.20))
                } else {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(theme.accentColor)
                            .frame(width: 5, height: 5)
                        Text("\(snapshot.currentYear)年剩 \(snapshot.yearRemainingDays) 天")
                            .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .kerning(0.25)
                            .foregroundColor(.white.opacity(0.92))
                        Spacer(minLength: 4)
                        if let midnight = nextMidnight {
                            HStack(spacing: 2) {
                                Text("今日")
                                Text(midnight, style: .timer)
                            }
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .monospacedDigit()
                            .kerning(0.2)
                            .foregroundColor(.white.opacity(0.74))
                            .lineLimit(1)
                        } else {
                            Text("今日剩 \(snapshot.dayRemainingHours)h")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .monospacedDigit()
                                .kerning(0.25)
                                .foregroundColor(.white.opacity(0.70))
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .widgetGlassCapsule(tint: theme.glassTint)
                }
                
                if showQuote && !quote.shortContent.isEmpty {
                    Text(quote.shortContent)
                        .font(.system(size: 9.5, weight: .regular))
                        .kerning(0.2)
                        .foregroundColor(.white.opacity(0.64))
                        .lineLimit(1)
                        .padding(.top, 7)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
