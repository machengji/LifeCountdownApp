import SwiftUI
import WidgetKit

/// 桌面中号小组件 (SystemMedium 2x4) · iOS 26/27 Liquid Glass 极简通透版
struct MediumWidgetView: View {
    let snapshot: LifeProgressSnapshot
    let quote: PhilosophyQuote
    var theme: AppThemeStyle = .starlight
    var showQuote: Bool = true
    var nextMidnight: Date? = nil
    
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
            
            // 右侧：高对比度大数字 + 单一液态玻璃胶囊 + 呼吸留白
            VStack(alignment: .leading, spacing: 0) {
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
                
                Spacer(minLength: 8)
                
                // 核心胶囊：相伴模式优先展示相伴时光，否则展示今日/年度焦点
                if let togetherDays = snapshot.togetherDays {
                    HStack(spacing: 6) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 10))
                            .foregroundColor(theme.primaryGlow)
                        Text("与\(snapshot.partnerName)相伴 \(togetherDays) 天")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .kerning(0.25)
                            .foregroundColor(.white.opacity(0.94))
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        Text("\(snapshot.nextAnniversaryYear ?? 1)周年剩\(snapshot.daysUntilNextAnniversary ?? 0)天")
                            .font(.system(size: 9.5, weight: .semibold))
                            .monospacedDigit()
                            .kerning(0.25)
                            .foregroundColor(theme.accentColor)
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
