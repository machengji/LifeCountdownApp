import WidgetKit
import SwiftUI
import AppIntents

/// 可配置液态玻璃小组件条目
struct ConfigurableLifeEntry: TimelineEntry {
    let date: Date
    let nextMidnight: Date
    let snapshot: LifeProgressSnapshot
    let quote: PhilosophyQuote
    let theme: AppThemeStyle
    let focusMode: WidgetFocusMode
    let showQuote: Bool
    let customCountdowns: [CustomCountdownEvent]
}

/// 基于 AppIntentConfiguration 的可配置时间轴提供者（轻量 <=15 条，单次读取防内存截断）
struct ConfigurableLifeTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ConfigurableLifeEntry {
        let now = Date()
        let input = SharedSnapshotReader.loadResolvedInput(asOf: now)
        return makeEntry(for: now, input: input, configuration: LifeWidgetConfigIntent())
    }
    
    func snapshot(for configuration: LifeWidgetConfigIntent, in context: Context) async -> ConfigurableLifeEntry {
        let now = Date()
        let input = SharedSnapshotReader.loadResolvedInput(
            customTogetherDateRaw: configuration.customTogetherDate,
            customPartnerName: configuration.customPartnerName,
            asOf: now
        )
        return makeEntry(for: now, input: input, configuration: configuration)
    }
    
    func timeline(for configuration: LifeWidgetConfigIntent, in context: Context) async -> Timeline<ConfigurableLifeEntry> {
        let now = Date()
        let calendar = Calendar.current
        
        // 1. 仅读取一次磁盘与 UserDefaults 配置，杜绝循环内重复 I/O
        let input = SharedSnapshotReader.loadResolvedInput(
            customTogetherDateRaw: configuration.customTogetherDate,
            customPartnerName: configuration.customPartnerName,
            asOf: now
        )
        
        // 记录组件级覆盖状态，便于主 App 识别冲突与提供一键重置
        let hasCustomPartner = !(configuration.customPartnerName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        let hasCustomDate = LifeCalculator.parseFlexibleDate(configuration.customTogetherDate ?? "") != nil
        let themeOverrideRaw: String? = (configuration.theme == .followApp) ? nil : configuration.theme.rawValue
        if hasCustomPartner || hasCustomDate || themeOverrideRaw != nil || configuration.focusMode != .balanced {
            AppSettings.saveIntentOverrideRecord(
                WidgetIntentOverrideRecord(
                    hasCustomPartnerName: hasCustomPartner,
                    hasCustomTogetherDate: hasCustomDate,
                    themeOverrideRaw: themeOverrideRaw,
                    focusModeRaw: configuration.focusMode.rawValue,
                    updatedAt: now.timeIntervalSince1970
                )
            )
        } else {
            AppSettings.clearIntentOverrideRecord()
        }
        
        var scheduleMap: [Int64: Date] = [:]
        func addDate(_ d: Date) {
            let key = Int64(d.timeIntervalSince1970.rounded())
            scheduleMap[key] = d
        }
        
        // 第 1 条：当前立即生效
        addDate(now)
        
        let todayStart = calendar.startOfDay(for: now)
        let nextMidnight = calendar.date(byAdding: .day, value: 1, to: todayStart) ?? now.addingTimeInterval(86400)
        
        // 第 2~5 条（至多 4 条）：今日每 3 小时进度节点（推进今日进度条，且绝不膨胀条数）
        for hourStep in [6, 12, 15, 18, 21] {
            if let tick = calendar.date(byAdding: .hour, value: hourStep, to: todayStart),
               tick > now.addingTimeInterval(60),
               tick < nextMidnight,
               scheduleMap.count < 5 {
                addDate(tick)
            }
        }
        
        // 未来 10 天每日 00:00:01（跨午夜 +1 秒防毫秒误差落回前一天，确保连续 10 天自动精准翻天）
        for dayOffset in 1...10 {
            if let dayStart = calendar.date(byAdding: .day, value: dayOffset, to: todayStart),
               let afterMidnight = calendar.date(byAdding: .second, value: 1, to: dayStart) {
                addDate(afterMidnight)
            }
        }
        
        let sortedDates = scheduleMap.keys.sorted().prefix(15).compactMap { scheduleMap[$0] }
        let entries = sortedDates.map { makeEntry(for: $0, input: input, configuration: configuration) }
        
        // 精准在下一个午夜过 5 秒请求补充新一轮时间轴，节省刷新预算
        let nextReload = calendar.date(byAdding: .second, value: 5, to: nextMidnight) ?? nextMidnight
        return Timeline(entries: entries, policy: .after(nextReload))
    }
    
    private func makeEntry(
        for date: Date,
        input: SharedResolvedInput,
        configuration: LifeWidgetConfigIntent
    ) -> ConfigurableLifeEntry {
        let calendar = Calendar.current
        let nextMidnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: date)) ?? date.addingTimeInterval(86400)
        
        let finalSnapshot = LifeCalculator.calculate(
            birthDate: input.birthDate,
            targetAge: input.targetAge,
            isTogetherEnabled: configuration.focusMode == .lifeOnly ? false : input.isTogetherEnabled,
            togetherDate: configuration.focusMode == .lifeOnly ? nil : input.togetherDate,
            partnerName: input.partnerName,
            asOf: date
        )
        
        let resolvedTheme: AppThemeStyle = (configuration.theme == .followApp) ? input.theme : configuration.theme.resolvedTheme(fallback: input.theme)
        let quote = PhilosophyQuoteRepository.todayQuote(for: date)
        return ConfigurableLifeEntry(
            date: date,
            nextMidnight: nextMidnight,
            snapshot: finalSnapshot,
            quote: quote,
            theme: resolvedTheme,
            focusMode: configuration.focusMode,
            showQuote: configuration.showQuote,
            customCountdowns: input.customCountdowns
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
                    SmallWidgetView(
                        snapshot: entry.snapshot,
                        theme: entry.theme,
                        customCountdowns: entry.customCountdowns
                    )
                }
            case .systemMedium:
                MediumWidgetView(
                    snapshot: entry.snapshot,
                    quote: entry.quote,
                    theme: entry.theme,
                    showQuote: entry.showQuote,
                    nextMidnight: entry.nextMidnight,
                    customCountdowns: entry.customCountdowns
                )
            case .systemLarge:
                LargeWidgetView(
                    snapshot: entry.snapshot,
                    quote: entry.quote,
                    theme: entry.theme,
                    showQuote: entry.showQuote,
                    nextMidnight: entry.nextMidnight,
                    customCountdowns: entry.customCountdowns
                )
            case .accessoryCircular, .accessoryRectangular, .accessoryInline:
                LockScreenWidgetView(snapshot: entry.snapshot, quote: entry.quote)
            default:
                SmallWidgetView(
                    snapshot: entry.snapshot,
                    theme: entry.theme,
                    customCountdowns: entry.customCountdowns
                )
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
