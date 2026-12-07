import SwiftUI
import WidgetKit

/// 桌面大号小组件 (SystemLarge 4x4) · iOS 26/27 Liquid Glass 极简通透版
/// 架构：超大数字锚点 + 发光进度环 + 2个液态玻璃胶囊 + 20点微光生命矩阵 + 留白箴言
struct LargeWidgetView: View {
    let snapshot: LifeProgressSnapshot
    let quote: PhilosophyQuote
    var theme: AppThemeStyle = .starlight
    var showQuote: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // MARK: - 1. 顶部主视觉区：超大数字锚点 + 发光环（无多余边框）
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("人生倒计时 · 目标 \(snapshot.targetAge) 岁")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.58))
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(snapshot.remainingLifeDays)")
                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .white.opacity(0.84)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                        
                        Text("天")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(theme.accentColor)
                    }
                    
                    Text("已走过 \(snapshot.passedLifeDays) 天 · 今日剩 \(snapshot.dayRemainingHours)h \(snapshot.dayRemainingMinutes)m")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundColor(.white.opacity(0.55))
                        .lineLimit(1)
                }
                
                Spacer(minLength: 6)
                
                // 右侧发光进度环
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.10), lineWidth: 7.5)
                    
                    Circle()
                        .trim(from: 0.0, to: CGFloat(min(snapshot.lifeProgressRatio, 1.0)))
                        .stroke(
                            AngularGradient(
                                colors: [theme.secondaryGlow, theme.primaryGlow, theme.secondaryGlow],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 7.5, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .shadow(color: theme.primaryGlow.opacity(0.40), radius: 8)
                    
                    VStack(spacing: 1) {
                        Text(String(format: "%.1f%%", snapshot.lifeProgressRatio * 100))
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text("已度过")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.white.opacity(0.55))
                    }
                }
                .frame(width: 84, height: 84)
            }
            
            Spacer(minLength: 14)
            
            // MARK: - 2. 中部核心液态玻璃胶囊（最多 2 枚，通透不拥挤）
            LiquidGlassGroup(spacing: 10) {
                HStack(spacing: 10) {
                    // 左侧：相伴时光胶囊（未开启则显示年度进程）
                    if let togetherDays = snapshot.togetherDays {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 5) {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 10.5))
                                    .foregroundColor(theme.primaryGlow)
                                Text("与\(snapshot.partnerName)相伴")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.85))
                                    .lineLimit(1)
                            }
                            
                            HStack(alignment: .firstTextBaseline, spacing: 3) {
                                Text("\(togetherDays)")
                                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                Text("天")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(theme.primaryGlow)
                            }
                            
                            Text("\(snapshot.nextAnniversaryYear ?? 1)周年剩 \(snapshot.daysUntilNextAnniversary ?? 0) 天")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.white.opacity(0.58))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(13)
                        .liquidGlassCard(cornerRadius: 18, tint: theme.primaryGlow.opacity(0.16))
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            Label("\(snapshot.currentYear) 年度", systemImage: "calendar")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(theme.accentColor)
                            
                            HStack(alignment: .firstTextBaseline, spacing: 3) {
                                Text("\(snapshot.yearRemainingDays)")
                                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                                Text("天剩余")
                                    .font(.system(size: 10.5, weight: .medium))
                                    .foregroundColor(.white.opacity(0.60))
                            }
                            
                            Text("已流逝 \(String(format: "%.0f%%", snapshot.yearProgressRatio * 100))")
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.55))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(13)
                        .liquidGlassCard(cornerRadius: 18, tint: theme.glassTint)
                    }
                    
                    // 右侧：时间流逝胶囊（年度 + 月度精简双条）
                    VStack(alignment: .leading, spacing: 9) {
                        compactProgressRow(
                            title: "\(snapshot.currentYear)年",
                            remain: "剩\(snapshot.yearRemainingDays)天",
                            ratio: snapshot.yearProgressRatio,
                            color: theme.secondaryGlow
                        )
                        
                        compactProgressRow(
                            title: "\(snapshot.currentMonth)月",
                            remain: "剩\(snapshot.monthRemainingDays)天",
                            ratio: snapshot.monthProgressRatio,
                            color: theme.primaryGlow
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(13)
                    .liquidGlassCard(cornerRadius: 18, tint: theme.glassTint)
                }
            }
            
            Spacer(minLength: 14)
            
            // MARK: - 3. 极简 20 点微光生命轨迹 + 底部留白箴言
            VStack(alignment: .leading, spacing: 10) {
                lifeDotTrajectory
                
                if showQuote && !quote.shortContent.isEmpty {
                    Text("“\(quote.shortContent)”")
                        .font(.system(size: 10.5, weight: .regular))
                        .foregroundColor(.white.opacity(0.58))
                        .lineLimit(1)
                }
            }
        }
        .padding(18)
        .unredacted()
        .widgetURL(URL(string: "lifecountdown://home"))
    }
    
    private func compactProgressRow(title: String, remain: String, ratio: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                Spacer()
                Text(remain)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.58))
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.12))
                    Capsule()
                        .fill(color)
                        .frame(width: max(4, min(geo.size.width, geo.size.width * CGFloat(ratio))))
                }
            }
            .frame(height: 4)
        }
    }
    
    private var lifeDotTrajectory: some View {
        let totalDots = 20
        let passedDots = Int(round(snapshot.lifeProgressRatio * Double(totalDots)))
        
        return HStack(spacing: 0) {
            ForEach(0..<totalDots, id: \.self) { idx in
                let isCurrent = idx == min(passedDots, totalDots - 1)
                let isPassed = idx < passedDots
                
                Circle()
                    .fill(
                        isCurrent
                        ? theme.accentColor
                        : (isPassed ? theme.primaryGlow.opacity(0.65) : Color.white.opacity(0.14))
                    )
                    .frame(width: isCurrent ? 7 : 5, height: isCurrent ? 7 : 5)
                    .shadow(color: isCurrent ? theme.accentColor.opacity(0.85) : .clear, radius: 4)
                
                if idx < totalDots - 1 {
                    Spacer(minLength: 2)
                }
            }
        }
    }
}
