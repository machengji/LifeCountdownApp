import SwiftUI
import WidgetKit

/// 桌面大号小组件 (SystemLarge 4x4) · 饱满光学玻璃高定版
/// 架构：顶部主视觉锚点（超大数字 + 发光进度环）+ 中部饱满双核光学玻璃卡 + 底部 24 点生命星光轨迹与年龄标尺
struct LargeWidgetView: View {
    let snapshot: LifeProgressSnapshot
    let quote: PhilosophyQuote
    var theme: AppThemeStyle = .starlight
    var showQuote: Bool = true
    var nextMidnight: Date? = nil
    var customCountdowns: [CustomCountdownEvent] = []
    
    private var topCountdowns: [CustomCountdownEvent] {
        let sorted = customCountdowns.sorted { lhs, rhs in
            if lhs.isPinned != rhs.isPinned { return lhs.isPinned }
            return lhs.targetDate < rhs.targetDate
        }
        return Array(sorted.prefix(3))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // MARK: - 1. 顶部主视觉区：相伴模式时以「在一起多久」为核心锚点 + 发光进度环
            HStack(alignment: .center, spacing: 14) {
                if let togetherDays = snapshot.togetherDays {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 5) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 11))
                                .foregroundColor(Color(red: 1.0, green: 0.48, blue: 0.68))
                            Text("和 \(snapshot.partnerName) 在一起 · 始于 \(snapshot.togetherDateFormatted ?? "")")
                                .font(.system(size: 11, weight: .semibold))
                                .kerning(0.25)
                                .foregroundColor(.white.opacity(0.75))
                                .lineLimit(1)
                        }
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(togetherDays)")
                                .font(.system(size: 40, weight: .heavy, design: .rounded))
                                .monospacedDigit()
                                .kerning(-1.4)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, Color(red: 1.0, green: 0.56, blue: 0.74)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                            
                            Text("天")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 1.0, green: 0.48, blue: 0.68))
                        }
                        
                        Text("距 \(snapshot.nextAnniversaryYear ?? 1) 周年剩 \(snapshot.daysUntilNextAnniversary ?? 0) 天 · 余生 \(snapshot.remainingLifeDays) 天")
                            .font(.system(size: 10.5, weight: .medium))
                            .monospacedDigit()
                            .kerning(0.25)
                            .foregroundColor(.white.opacity(0.68))
                            .lineLimit(1)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("人生倒计时 · 目标 \(snapshot.targetAge) 岁")
                            .font(.system(size: 11, weight: .semibold))
                            .kerning(0.25)
                            .foregroundColor(.white.opacity(0.68))
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(snapshot.remainingLifeDays)")
                                .font(.system(size: 40, weight: .heavy, design: .rounded))
                                .monospacedDigit()
                                .kerning(-1.4)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, .white.opacity(0.86)],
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
                        
                        Text("已走过 \(snapshot.passedLifeDays) 天 · 规划 \(snapshot.totalLifeDays) 天")
                            .font(.system(size: 10.5, weight: .medium))
                            .monospacedDigit()
                            .kerning(0.25)
                            .foregroundColor(.white.opacity(0.65))
                            .lineLimit(1)
                    }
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
                        .shadow(color: theme.primaryGlow.opacity(0.42), radius: 8)
                    
                    VStack(spacing: 1) {
                        Text(String(format: "%.1f%%", snapshot.lifeProgressRatio * 100))
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .kerning(-0.3)
                            .foregroundColor(.white)
                        Text("已度过")
                            .font(.system(size: 9, weight: .medium))
                            .kerning(0.25)
                            .foregroundColor(.white.opacity(0.65))
                    }
                }
                .frame(width: 84, height: 84)
            }
            
            // MARK: - 2. 中部饱满双核光学玻璃卡（WidgetKit 稳定渲染，彻底撑满中间区域）
            HStack(spacing: 10) {
                // 左卡：相伴时光或年度核心卡
                if let togetherDays = snapshot.togetherDays {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 5) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 10.5))
                                .foregroundColor(theme.primaryGlow)
                            Text("与\(snapshot.partnerName)相伴")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.white.opacity(0.88))
                                .lineLimit(1)
                        }
                        
                        Spacer(minLength: 6)
                        
                        HStack(alignment: .firstTextBaseline, spacing: 3) {
                            Text("\(togetherDays)")
                                .font(.system(size: 26, weight: .heavy, design: .rounded))
                                .monospacedDigit()
                                .kerning(-0.8)
                                .foregroundColor(.white)
                                .minimumScaleFactor(0.7)
                                .lineLimit(1)
                            Text("天")
                                .font(.system(size: 11.5, weight: .bold))
                                .foregroundColor(theme.primaryGlow)
                        }
                        
                        Spacer(minLength: 6)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            compactProgressBar(
                                ratio: snapshot.anniversaryProgressRatio ?? 0.5,
                                color: theme.primaryGlow
                            )
                            Text("\(snapshot.nextAnniversaryYear ?? 1)周年剩 \(snapshot.daysUntilNextAnniversary ?? 0) 天")
                                .font(.system(size: 10, weight: .semibold))
                                .monospacedDigit()
                                .kerning(0.25)
                                .foregroundColor(theme.primaryGlow.opacity(0.95))
                                .lineLimit(1)
                        }
                        
                        Spacer(minLength: 4)
                        
                        Text("余生同行 \(snapshot.togetherRemainingDays ?? snapshot.remainingLifeDays) 天")
                            .font(.system(size: 9.5, weight: .medium))
                            .monospacedDigit()
                            .kerning(0.25)
                            .foregroundColor(.white.opacity(0.65))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(13)
                    .widgetGlassCard(cornerRadius: 18, tint: theme.primaryGlow)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        Label("\(snapshot.currentYear) 年度剩余", systemImage: "calendar")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(theme.accentColor)
                            .lineLimit(1)
                        
                        Spacer(minLength: 6)
                        
                        HStack(alignment: .firstTextBaseline, spacing: 3) {
                            Text("\(snapshot.yearRemainingDays)")
                                .font(.system(size: 26, weight: .heavy, design: .rounded))
                                .monospacedDigit()
                                .kerning(-0.8)
                                .foregroundColor(.white)
                                .minimumScaleFactor(0.7)
                                .lineLimit(1)
                            Text("天")
                                .font(.system(size: 11.5, weight: .bold))
                                .foregroundColor(theme.accentColor)
                        }
                        
                        Spacer(minLength: 6)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            compactProgressBar(
                                ratio: snapshot.yearProgressRatio,
                                color: theme.accentColor
                            )
                            Text("今年已流逝 \(String(format: "%.0f%%", snapshot.yearProgressRatio * 100))")
                                .font(.system(size: 10, weight: .medium))
                                .monospacedDigit()
                                .kerning(0.25)
                                .foregroundColor(.white.opacity(0.70))
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(13)
                    .widgetGlassCard(cornerRadius: 18, tint: theme.primaryGlow)
                }
                
                // 右卡：若有自定义倒计时优先展示（最多 3 条），否则展示年 / 月 / 日三联进度条
                VStack(alignment: .leading, spacing: 0) {
                    if !topCountdowns.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 9.5))
                                .foregroundColor(theme.accentColor)
                            Text("重要倒计时")
                                .font(.system(size: 10.5, weight: .semibold))
                                .foregroundColor(.white.opacity(0.88))
                        }
                        Spacer(minLength: 6)
                        ForEach(Array(topCountdowns.enumerated()), id: \.element.id) { idx, item in
                            HStack(spacing: 5) {
                                Image(systemName: item.icon)
                                    .font(.system(size: 9.5))
                                    .foregroundColor(theme.accentColor)
                                Text(item.title)
                                    .font(.system(size: 10.5, weight: .medium))
                                    .foregroundColor(.white.opacity(0.90))
                                    .lineLimit(1)
                                Spacer(minLength: 4)
                                Text(item.dayDelta(asOf: snapshot.currentDate) == 0 ? "今天" : "\(item.statusPrefix(asOf: snapshot.currentDate))\(item.absoluteDays(asOf: snapshot.currentDate))天")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundColor(theme.accentColor)
                                    .lineLimit(1)
                            }
                            if idx < topCountdowns.count - 1 {
                                Spacer(minLength: 6)
                            }
                        }
                    } else {
                        compactProgressRow(
                            title: "\(snapshot.currentYear)年",
                            remain: "剩\(snapshot.yearRemainingDays)天",
                            ratio: snapshot.yearProgressRatio,
                            color: theme.secondaryGlow
                        )
                        
                        Spacer(minLength: 6)
                        
                        compactProgressRow(
                            title: "\(snapshot.currentMonth)月",
                            remain: "剩\(snapshot.monthRemainingDays)天",
                            ratio: snapshot.monthProgressRatio,
                            color: theme.primaryGlow
                        )
                        
                        Spacer(minLength: 6)
                        
                        if let midnight = nextMidnight {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("今日剩余")
                                        .font(.system(size: 10.5, weight: .semibold))
                                        .kerning(0.25)
                                        .foregroundColor(.white.opacity(0.92))
                                    Spacer(minLength: 4)
                                    Text(midnight, style: .timer)
                                        .font(.system(size: 9.5, weight: .medium, design: .rounded))
                                        .monospacedDigit()
                                        .multilineTextAlignment(.trailing)
                                        .foregroundColor(.white.opacity(0.75))
                                        .lineLimit(1)
                                }
                                compactProgressBar(ratio: snapshot.dayProgressRatio, color: theme.accentColor)
                            }
                        } else {
                            compactProgressRow(
                                title: "今日",
                                remain: "剩\(snapshot.dayRemainingHours)h\(snapshot.dayRemainingMinutes)m",
                                ratio: snapshot.dayProgressRatio,
                                color: theme.accentColor
                            )
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(13)
                .widgetGlassCard(cornerRadius: 18, tint: theme.secondaryGlow)
            }
            .frame(maxHeight: .infinity)
            
            // MARK: - 3. 底部：年龄标尺 + 24点微光生命轨迹 + 留白箴言
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("0岁")
                        .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                        .kerning(0.25)
                        .foregroundColor(.white.opacity(0.65))
                    Spacer()
                    Text("已走过 \(String(format: "%.1f%%", snapshot.lifeProgressRatio * 100))")
                        .font(.system(size: 9.5, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .kerning(0.25)
                        .foregroundColor(theme.accentColor)
                    Spacer()
                    Text("\(snapshot.targetAge)岁")
                        .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                        .kerning(0.25)
                        .foregroundColor(.white.opacity(0.65))
                }
                
                lifeDotTrajectory
                
                if showQuote && !quote.shortContent.isEmpty {
                    Text("“\(quote.shortContent)”")
                        .font(.system(size: 10.5, weight: .regular))
                        .kerning(0.2)
                        .foregroundColor(.white.opacity(0.68))
                        .lineLimit(1)
                }
            }
        }
        .padding(16)
        .unredacted()
        .widgetURL(URL(string: "lifecountdown://home"))
    }
    
    private func compactProgressBar(ratio: Double, color: Color) -> some View {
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
    
    private func compactProgressRow(title: String, remain: String, ratio: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 10.5, weight: .semibold))
                    .kerning(0.25)
                    .foregroundColor(.white.opacity(0.92))
                Spacer()
                Text(remain)
                    .font(.system(size: 9.5, weight: .medium, design: .rounded))
                    .monospacedDigit()
                    .kerning(0.25)
                    .foregroundColor(.white.opacity(0.68))
                    .lineLimit(1)
            }
            
            compactProgressBar(ratio: ratio, color: color)
        }
    }
    
    private var lifeDotTrajectory: some View {
        let totalDots = 24
        let passedDots = Int(round(snapshot.lifeProgressRatio * Double(totalDots)))
        
        return HStack(spacing: 0) {
            ForEach(0..<totalDots, id: \.self) { idx in
                let isCurrent = idx == min(passedDots, totalDots - 1)
                let isPassed = idx < passedDots
                
                Circle()
                    .fill(
                        isCurrent
                        ? theme.accentColor
                        : (isPassed ? theme.primaryGlow.opacity(0.70) : Color.white.opacity(0.15))
                    )
                    .frame(width: isCurrent ? 7.5 : 4.5, height: isCurrent ? 7.5 : 4.5)
                    .shadow(color: isCurrent ? theme.accentColor.opacity(0.85) : .clear, radius: 4)
                
                if idx < totalDots - 1 {
                    Spacer(minLength: 1.5)
                }
            }
        }
    }
}
