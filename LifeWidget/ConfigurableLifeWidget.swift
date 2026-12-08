import WidgetKit
import SwiftUI
import AppIntents

/// 可配置液态玻璃小组件条目
struct ConfigurableLifeEntry: TimelineEntry {
    let date: Date
    let snapshot: LifeProgressSnapshot
    let quote: PhilosophyQuote
    let theme: AppThemeStyle
    let focusMode: WidgetFocusMode
    let showQuote: Bool
}

/// 基于 AppIntentConfiguration 的可配置时间轴提供者
struct ConfigurableLifeTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ConfigurableLifeEntry {
        makeEntry(for: Date(), configuration: LifeWidgetConfigIntent())
    }
    
    func snapshot(for configuration: LifeWidgetConfigIntent, in context: Context) async -> ConfigurableLifeEntry {
        makeEntry(for: Date(), configuration: configuration)
    }
    
    func timeline(for configuration: LifeWidgetConfigIntent, in context: Context) async -> Timeline<ConfigurableLifeEntry> {
        let now = Date()
        let calendar = Calendar.current
        var scheduleMap: [Int64: Date] = [:]
        
        func addDate(_ d: Date) {
            let key = Int64(d.timeIntervalSince1970.rounded())
            scheduleMap[key] = d
        }
        
        // 1. 立即条目
        addDate(now)
        
        // 2. 未来 24 小时内每 15 分钟整点（含精确的次日 00:00 零点，保证小时/分钟倒计时持续准确推进）
        let minute = calendar.component(.minute, from: now)
        let second = calendar.component(.second, from: now)
        let minutesToNextQuarter = 15 - (minute % 15)
        if let baseQuarter = calendar.date(byAdding: .minute, value: minutesToNextQuarter, to: now),
           let alignedQuarter = calendar.date(byAdding: .second, value: -second, to: baseQuarter) {
            for step in 0..<96 {
                if let tick = calendar.date(byAdding: .minute, value: step * 15, to: alignedQuarter) {
                    addDate(tick)
                }
            }
        }
        
        // 3. 未来 7 天每日 00:00 零点及早/中/晚节点（即使 iOS 多天不唤醒 Extension，跨午夜也能由系统自动精准翻天）
        let todayStart = calendar.startOfDay(for: now)
        for dayOffset in 1...7 {
            if let dayStart = calendar.date(byAdding: .day, value: dayOffset, to: todayStart) {
                for hourOffset in [0, 6, 12, 18] {
                    if let node = calendar.date(byAdding: .hour, value: hourOffset, to: dayStart) {
                        addDate(node)
                    }
                }
            }
        }
        
        let sortedDates = scheduleMap.keys.sorted().compactMap { scheduleMap[$0] }
        let entries = sortedDates.map { makeEntry(for: $0, configuration: configuration) }
        
        // 每 6 小时请求系统补充刷新一次未来时间轴
        let nextReload = calendar.date(byAdding: .hour, value: 6, to: now) ?? now.addingTimeInterval(21600)
        return Timeline(entries: entries, policy: .after(nextReload))
    }
    
    private func makeEntry(for date: Date, configuration: LifeWidgetConfigIntent) -> ConfigurableLifeEntry {
        let rawSnapshot = SharedSnapshotReader.loadCurrentSnapshot(
            customTogetherDateRaw: configuration.customTogetherDate,
            customPartnerName: configuration.customPartnerName,
            asOf: date
        )
        
        // 根据展示焦点调整是否显示相伴字段
        let finalSnapshot: LifeProgressSnapshot
        if configuration.focusMode == .lifeOnly {
            finalSnapshot = LifeCalculator.calculate(
                birthDate: rawSnapshot.birthDate,
                targetAge: rawSnapshot.targetAge,
                isTogetherEnabled: false,
                togetherDate: nil,
                partnerName: rawSnapshot.partnerName,
                asOf: date
            )
        } else {
            finalSnapshot = rawSnapshot
        }
        
        let quote = PhilosophyQuoteRepository.todayQuote(for: date)
        return ConfigurableLifeEntry(
            date: date,
            snapshot: finalSnapshot,
            quote: quote,
            theme: configuration.theme.resolvedTheme(),
            focusMode: configuration.focusMode,
            showQuote: configuration.showQuote
        )
    }
}

/// 可配置液态玻璃小组件视图
struct ConfigurableLifeWidgetEntryView: View {
    let entry: ConfigurableLifeEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                if entry.focusMode == .togetherFocus, let togetherDays = entry.snapshot.togetherDays {
                    togetherSmallGlassView(days: togetherDays)
                } else {
                    SmallWidgetView(snapshot: entry.snapshot, theme: entry.theme)
                }
            case .systemMedium:
                MediumWidgetView(
                    snapshot: entry.snapshot,
                    quote: entry.quote,
                    theme: entry.theme,
                    showQuote: entry.showQuote
                )
            case .systemLarge:
                LargeWidgetView(
                    snapshot: entry.snapshot,
                    quote: entry.quote,
                    theme: entry.theme,
                    showQuote: entry.showQuote
                )
            case .accessoryCircular, .accessoryRectangular, .accessoryInline:
                LockScreenWidgetView(snapshot: entry.snapshot, quote: entry.quote)
            default:
                SmallWidgetView(snapshot: entry.snapshot, theme: entry.theme)
            }
        }
        .unredacted()
        .liquidWidgetContainerBackground(theme: entry.theme)
    }
    
    private func togetherSmallGlassView(days: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(entry.snapshot.partnerName, systemImage: "heart.fill")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(entry.theme.primaryGlow)
                    .lineLimit(1)
                Spacer()
                Text("第\(entry.snapshot.nextAnniversaryYear ?? 1)年")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .kerning(0.25)
                    .foregroundColor(.white.opacity(0.78))
            }
            
            Spacer(minLength: 0)
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text("\(days)")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .kerning(-0.8)
                        .foregroundColor(.white)
                        .minimumScaleFactor(0.7)
                    Text("天")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(entry.theme.primaryGlow)
                }
                if let formatted = entry.snapshot.togetherDateFormatted {
                    Text("始于 \(formatted)")
                        .font(.system(size: 9))
                        .monospacedDigit()
                        .kerning(0.25)
                        .foregroundColor(.white.opacity(0.65))
                }
            }
            
            Spacer(minLength: 0)
            
            HStack {
                Text("周年剩 \(entry.snapshot.daysUntilNextAnniversary ?? 0) 天")
                    .font(.system(size: 9.5, weight: .semibold))
                    .monospacedDigit()
                    .kerning(0.25)
                    .foregroundColor(.white.opacity(0.90))
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .widgetGlassCapsule(tint: entry.theme.primaryGlow)
        }
        .padding(12)
    }
}

extension View {
    /// 适配 iOS 26/27 Liquid Glass 极简通透风的小组件容器背景
    /// 去掉多余边框，保留柔和氛围微光，让系统玻璃材质自然折射壁纸
    func liquidWidgetContainerBackground(theme: AppThemeStyle) -> some View {
        self.containerBackground(for: .widget) {
            ZStack {
                LinearGradient(
                    colors: theme.backgroundColors.map { $0.opacity(0.86) },
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                RadialGradient(
                    colors: [theme.primaryGlow.opacity(0.18), Color.clear],
                    center: .topTrailing,
                    startRadius: 8,
                    endRadius: 210
                )
                
                RadialGradient(
                    colors: [theme.secondaryGlow.opacity(0.13), Color.clear],
                    center: .bottomLeading,
                    startRadius: 12,
                    endRadius: 190
                )
            }
        }
    }
}

/// 可配置液态玻璃小组件声明
struct ConfigurableLifeWidget: Widget {
    let kind: String = "ConfigurableLifeWidget"
    
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: LifeWidgetConfigIntent.self,
            provider: ConfigurableLifeTimelineProvider()
        ) { entry in
            ConfigurableLifeWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("人生倒计时")
        .description("光学玻璃质感，支持长按编辑主题风格、展示焦点、箴言开关与相伴纪念日。")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
        .contentMarginsDisabled()
    }
}
