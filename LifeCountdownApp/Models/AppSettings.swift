import Foundation
import WidgetKit
import Combine

/// 共享存储配置数据结构（用于主 App 与 WidgetExtension 物理文件直接共享）
struct SharedAppConfig: Codable, Equatable {
    var birthDateTimestamp: Double
    var targetAge: Int
    var userName: String
    var customMotto: String
    var isTogetherEnabled: Bool
    var togetherDateTimestamp: Double?
    var partnerName: String
    var themeStyleRaw: String?
    var hasCompletedOnboarding: Bool?
    var customCountdowns: [CustomCountdownEvent]?
    var lastUpdated: Double
    var source: String? // "app" | "intent" | "migration"
}

/// 共享配置冲突解决与来源枚举
enum ConfigSyncSource: String {
    case app
    case intent
    case migration
}

/// 桌面小组件手动覆盖记录（用于主 App 诊断提示，防止误以为“数据不同步”）
struct WidgetIntentOverrideRecord: Codable, Equatable {
    var hasCustomPartnerName: Bool
    var hasCustomTogetherDate: Bool
    var themeOverrideRaw: String?
    var focusModeRaw: String
    var updatedAt: Double
    
    var hasAnyOverride: Bool {
        hasCustomPartnerName || hasCustomTogetherDate || themeOverrideRaw != nil || focusModeRaw != "balanced"
    }
    
    var summaryDescription: String {
        var parts: [String] = []
        if hasCustomPartnerName { parts.append("伴侣称呼") }
        if hasCustomTogetherDate { parts.append("相伴起始日") }
        if let t = themeOverrideRaw, !t.isEmpty { parts.append("独立主题") }
        if focusModeRaw != "balanced" { parts.append("展示焦点") }
        return parts.joined(separator: "、")
    }
}

/// 小组件同步通道体检报告（用于排查侧载/证书 AppGroup 失配导致的不同步）
struct SyncDiagnostics {
    let bundleIdentifier: String
    let provisionAppGroups: [String]
    let activeContainerGroups: [String]
    let lastUpdated: Double
    let intentOverride: WidgetIntentOverrideRecord?
    
    var isSharedContainerReady: Bool {
        !activeContainerGroups.isEmpty
    }
}

/// 用户全局偏好配置与小组件共享数据管理器
final class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    static let defaultAppGroup = "group.com.lifecountdown.app"
    private static let configFileName = "life_config.json"
    private static let intentOverrideFileName = "widget_intent_override.json"
    
    /// 防止 syncFromSharedIfNewer 与 didSet 写回形成死循环
    private var isApplyingExternalConfig = false
    /// 合并短时间内的连续属性变更（如滑块/Stepper/TextField 输入）
    private var pendingPersistWorkItem: DispatchWorkItem?
    private var pendingReloadWidgets = false
    
    /// 从当前 App 或 Extension 捆绑包中动态解析 embedded.mobileprovision 中的真实 App Group 授权
    static func detectAppGroupsFromProvision() -> [String] {
        var foundGroups: [String] = []
        guard let provisionUrl = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
              let provisionData = try? Data(contentsOf: provisionUrl) else {
            return foundGroups
        }
        
        guard let contentString = String(data: provisionData, encoding: .isoLatin1) else {
            return foundGroups
        }
        
        guard let xmlStart = contentString.range(of: "<?xml"),
              let xmlEnd = contentString.range(of: "</plist>", range: xmlStart.lowerBound..<contentString.endIndex) else {
            return foundGroups
        }
        
        let xmlSubstring = contentString[xmlStart.lowerBound..<xmlEnd.upperBound]
        guard let xmlData = xmlSubstring.data(using: .utf8),
              let plist = try? PropertyListSerialization.propertyList(from: xmlData, options: [], format: nil) as? [String: Any],
              let entitlements = plist["Entitlements"] as? [String: Any],
              let groups = entitlements["com.apple.security.application-groups"] as? [String] else {
            return foundGroups
        }
        
        for g in groups where !g.isEmpty && !foundGroups.contains(g) {
            foundGroups.append(g)
        }
        return foundGroups
    }
    
    /// 将 Widget Extension 的 BundleID 归一化为主 App 的 BundleID
    /// 兼容 .LifeWidget / .widget / .Widget 以及侧载工具追加的任意扩展末段
    private static func normalizedHostBundleIdentifier() -> String? {
        guard let bundleId = Bundle.main.bundleIdentifier, !bundleId.isEmpty else { return nil }
        let knownSuffixes = [".LifeWidget", ".widget", ".Widget", ".LifeWidgetExtension"]
        for suffix in knownSuffixes {
            if bundleId.hasSuffix(suffix) {
                return String(bundleId.dropLast(suffix.count))
            }
        }
        // 若当前进程位于 .appex 扩展包中，剥离最后一段后缀作为宿主 BundleID
        if Bundle.main.bundleURL.pathExtension.lowercased() == "appex",
           let lastDot = bundleId.lastIndex(of: ".") {
            return String(bundleId[..<lastDot])
        }
        return bundleId
    }
    
    /// 获取当前可能存在的所有 AppGroup 标识符候选（优先使用签名描述文件中的真实 Group）
    static var appGroupCandidates: [String] {
        var candidates: [String] = []
        
        // 1. 最优先：动态从签名 embedded.mobileprovision 中读取真实的 App Group
        for g in detectAppGroupsFromProvision() where !candidates.contains(g) {
            candidates.append(g)
        }
        
        // 2. 次优先：基于宿主真实 BundleID 推断的 Group（兼容侧载重命名）
        if let hostId = normalizedHostBundleIdentifier() {
            let customGroup = "group.\(hostId)"
            if !candidates.contains(customGroup) {
                candidates.append(customGroup)
            }
        }
        
        // 3. 工程默认 App Group
        if !candidates.contains(defaultAppGroup) {
            candidates.append(defaultAppGroup)
        }
        return candidates
    }
    
    private let standardDefaults = UserDefaults.standard
    
    enum Keys {
        static let birthDate = "user_birth_date"
        static let targetAge = "user_target_age"
        static let userName = "user_name"
        static let customMotto = "user_custom_motto"
        static let isTogetherEnabled = "is_together_enabled"
        static let togetherDate = "user_together_date"
        static let partnerName = "user_partner_name"
        static let themeStyle = "user_theme_style"
        static let hasCompletedOnboarding = "has_completed_onboarding"
        static let customCountdowns = "user_custom_countdowns_json"
        static let intentOverrideRecord = "widget_intent_override_record_json"
        static let lastUpdated = "user_config_last_updated"
    }
    
    @Published var birthDate: Date {
        didSet { schedulePersist(reloadWidgets: true) }
    }
    
    @Published var targetAge: Int {
        didSet { schedulePersist(reloadWidgets: true) }
    }
    
    @Published var userName: String {
        didSet { schedulePersist(reloadWidgets: false) }
    }
    
    @Published var customMotto: String {
        didSet { schedulePersist(reloadWidgets: false) }
    }
    
    @Published var isTogetherEnabled: Bool {
        didSet { schedulePersist(reloadWidgets: true) }
    }
    
    @Published var togetherDate: Date {
        didSet { schedulePersist(reloadWidgets: true) }
    }
    
    @Published var partnerName: String {
        didSet { schedulePersist(reloadWidgets: true) }
    }
    
    @Published var themeStyleRaw: String {
        didSet { schedulePersist(reloadWidgets: true) }
    }
    
    @Published var hasCompletedOnboarding: Bool {
        didSet { schedulePersist(reloadWidgets: false) }
    }
    
    @Published var customCountdowns: [CustomCountdownEvent] {
        didSet { schedulePersist(reloadWidgets: true) }
    }
    
    private(set) var lastUpdated: Double = 0
    
    var themeStyle: AppThemeStyle {
        get { AppThemeStyle(rawValue: themeStyleRaw) ?? .starlight }
        set { themeStyleRaw = newValue.rawValue }
    }
    
    init() {
        let resolved = AppSettings.resolveLatestConfig()
        
        self.isApplyingExternalConfig = true
        self.birthDate = Date(timeIntervalSince1970: resolved.birthDateTimestamp)
        self.targetAge = resolved.targetAge
        self.userName = resolved.userName
        self.customMotto = resolved.customMotto
        self.isTogetherEnabled = resolved.isTogetherEnabled
        if let ts = resolved.togetherDateTimestamp, ts > 0 {
            self.togetherDate = Date(timeIntervalSince1970: ts)
        } else {
            var comp = DateComponents()
            comp.year = 2025
            comp.month = 7
            comp.day = 6
            self.togetherDate = Calendar.current.date(from: comp) ?? Date()
        }
        self.partnerName = resolved.partnerName
        self.themeStyleRaw = resolved.themeStyleRaw ?? AppThemeStyle.starlight.rawValue
        self.hasCompletedOnboarding = resolved.hasCompletedOnboarding ?? false
        self.customCountdowns = resolved.customCountdowns ?? []
        self.lastUpdated = resolved.lastUpdated
        self.isApplyingExternalConfig = false
        
        // 仅在尚未存在共享快照时做首次迁移写入
        if AppSettings.loadSharedConfigFromFile() == nil {
            persistAll(source: .migration, reloadWidgets: false)
        }
    }
    
    // MARK: - 自定义倒计时 CRUD
    
    func upsertCountdown(_ event: CustomCountdownEvent) {
        if let idx = customCountdowns.firstIndex(where: { $0.id == event.id }) {
            customCountdowns[idx] = event
        } else {
            customCountdowns.append(event)
        }
        sortCountdowns()
        persistAll(source: .app, reloadWidgets: true)
    }
    
    func deleteCountdown(id: UUID) {
        customCountdowns.removeAll { $0.id == id }
        persistAll(source: .app, reloadWidgets: true)
    }
    
    func togglePinCountdown(id: UUID) {
        guard let idx = customCountdowns.firstIndex(where: { $0.id == id }) else { return }
        customCountdowns[idx].isPinned.toggle()
        sortCountdowns()
        persistAll(source: .app, reloadWidgets: true)
    }
    
    private func sortCountdowns() {
        customCountdowns.sort { lhs, rhs in
            if lhs.isPinned != rhs.isPinned { return lhs.isPinned }
            return lhs.targetDate < rhs.targetDate
        }
    }
    
    /// 延迟合并连续变更，防止快速调节 Stepper / 输入框时高频写盘与刷组件
    private func schedulePersist(reloadWidgets: Bool, delay: TimeInterval = 0.20) {
        guard !isApplyingExternalConfig else { return }
        pendingReloadWidgets = pendingReloadWidgets || reloadWidgets
        pendingPersistWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            let shouldReload = self.pendingReloadWidgets
            self.pendingReloadWidgets = false
            self.persistAll(source: .app, reloadWidgets: shouldReload)
        }
        pendingPersistWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }
    
    /// App 退到后台或切回桌面时立即冲刷未落盘改动，避免防抖任务被挂起导致小组件读到旧值
    func flushPendingPersistIfNeeded() {
        guard pendingPersistWorkItem != nil else { return }
        let shouldReload = pendingReloadWidgets
        pendingReloadWidgets = false
        persistAll(source: .app, reloadWidgets: shouldReload)
    }
    
    /// 保存并广播刷新小组件（支持外部显式调用立即落盘）
    func persistAll(source: ConfigSyncSource = .app, reloadWidgets: Bool = true) {
        pendingPersistWorkItem?.cancel()
        pendingPersistWorkItem = nil
        pendingReloadWidgets = false
        
        let now = Date().timeIntervalSince1970
        lastUpdated = now
        
        let config = SharedAppConfig(
            birthDateTimestamp: birthDate.timeIntervalSince1970,
            targetAge: targetAge,
            userName: userName,
            customMotto: customMotto,
            isTogetherEnabled: isTogetherEnabled,
            togetherDateTimestamp: togetherDate.timeIntervalSince1970,
            partnerName: partnerName,
            themeStyleRaw: themeStyleRaw,
            hasCompletedOnboarding: hasCompletedOnboarding,
            customCountdowns: customCountdowns,
            lastUpdated: now,
            source: source.rawValue
        )
        
        AppSettings.writeConfigToAllStores(config)
        
        if reloadWidgets {
            notifyWidgetReload()
        }
    }
    
    /// 场景回到前台时检查共享存储是否有更新，按 lastUpdated 合并
    func syncFromSharedIfNewer() {
        let latest = AppSettings.resolveLatestConfig()
        guard latest.lastUpdated > self.lastUpdated + 0.001 else { return }
        
        isApplyingExternalConfig = true
        self.birthDate = Date(timeIntervalSince1970: latest.birthDateTimestamp)
        if (40...120).contains(latest.targetAge) {
            self.targetAge = latest.targetAge
        }
        if !latest.userName.isEmpty {
            self.userName = latest.userName
        }
        if !latest.customMotto.isEmpty {
            self.customMotto = latest.customMotto
        }
        self.isTogetherEnabled = latest.isTogetherEnabled
        if let ts = latest.togetherDateTimestamp, ts > 0 {
            self.togetherDate = Date(timeIntervalSince1970: ts)
        }
        if !latest.partnerName.isEmpty {
            self.partnerName = latest.partnerName
        }
        if let themeRaw = latest.themeStyleRaw, !themeRaw.isEmpty {
            self.themeStyleRaw = themeRaw
        }
        if let onboarded = latest.hasCompletedOnboarding {
            self.hasCompletedOnboarding = onboarded
        }
        if let countdowns = latest.customCountdowns {
            self.customCountdowns = countdowns
        }
        self.lastUpdated = latest.lastUpdated
        isApplyingExternalConfig = false
    }
    
    func notifyWidgetReload() {
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    /// 获取同步通道体检信息
    func syncDiagnostics() -> SyncDiagnostics {
        let activeGroups = AppSettings.appGroupCandidates.filter {
            FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) != nil
        }
        return SyncDiagnostics(
            bundleIdentifier: Bundle.main.bundleIdentifier ?? "unknown",
            provisionAppGroups: AppSettings.detectAppGroupsFromProvision(),
            activeContainerGroups: activeGroups,
            lastUpdated: lastUpdated,
            intentOverride: AppSettings.loadIntentOverrideRecord()
        )
    }
    
    // MARK: - 小组件 Intent 覆盖状态记录（跨进程诊断）
    static func saveIntentOverrideRecord(_ record: WidgetIntentOverrideRecord) {
        guard let data = try? JSONEncoder().encode(record) else { return }
        for group in appGroupCandidates {
            if let ud = UserDefaults(suiteName: group) {
                ud.set(data, forKey: Keys.intentOverrideRecord)
            }
            if let containerUrl = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) {
                let fileUrl = containerUrl.appendingPathComponent(intentOverrideFileName)
                try? data.write(to: fileUrl, options: .atomic)
            }
        }
        UserDefaults.standard.set(data, forKey: Keys.intentOverrideRecord)
    }
    
    static func clearIntentOverrideRecord() {
        for group in appGroupCandidates {
            if let ud = UserDefaults(suiteName: group) {
                ud.removeObject(forKey: Keys.intentOverrideRecord)
            }
            if let containerUrl = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) {
                let fileUrl = containerUrl.appendingPathComponent(intentOverrideFileName)
                try? FileManager.default.removeItem(at: fileUrl)
            }
        }
        UserDefaults.standard.removeObject(forKey: Keys.intentOverrideRecord)
    }
    
    static func loadIntentOverrideRecord() -> WidgetIntentOverrideRecord? {
        var candidates: [WidgetIntentOverrideRecord] = []
        for group in appGroupCandidates {
            if let containerUrl = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) {
                let fileUrl = containerUrl.appendingPathComponent(intentOverrideFileName)
                if FileManager.default.fileExists(atPath: fileUrl.path),
                   let data = try? Data(contentsOf: fileUrl),
                   let rec = try? JSONDecoder().decode(WidgetIntentOverrideRecord.self, from: data),
                   rec.hasAnyOverride {
                    candidates.append(rec)
                }
            }
            if let ud = UserDefaults(suiteName: group),
               let data = ud.data(forKey: Keys.intentOverrideRecord),
               let rec = try? JSONDecoder().decode(WidgetIntentOverrideRecord.self, from: data),
               rec.hasAnyOverride {
                candidates.append(rec)
            }
        }
        if let data = UserDefaults.standard.data(forKey: Keys.intentOverrideRecord),
           let rec = try? JSONDecoder().decode(WidgetIntentOverrideRecord.self, from: data),
           rec.hasAnyOverride {
            candidates.append(rec)
        }
        return candidates.max(by: { $0.updatedAt < $1.updatedAt })
    }
    
    /// 计算从相伴起始日到指定日期的自然日天数
    func calculatedTogetherDays(asOf date: Date = Date()) -> Int {
        let cal = Calendar.current
        let startOfTogether = cal.startOfDay(for: togetherDate)
        let startOfCurrent = cal.startOfDay(for: date)
        let diff = cal.dateComponents([.day], from: startOfTogether, to: startOfCurrent).day ?? 0
        return max(0, diff)
    }
    
    // MARK: - 跨进程统一读写与冲突解决（LWW: lastUpdated）
    
    static func getSharedFileUrls() -> [URL] {
        var urls: [URL] = []
        for group in appGroupCandidates {
            if let containerUrl = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) {
                let fileUrl = containerUrl.appendingPathComponent(configFileName)
                urls.append(fileUrl)
            }
        }
        return urls
    }
    
    static func saveSharedConfigToFile(_ config: SharedAppConfig) {
        guard let data = try? JSONEncoder().encode(config) else { return }
        for url in getSharedFileUrls() {
            try? data.write(to: url, options: .atomic)
        }
    }
    
    static func loadSharedConfigFromFile() -> SharedAppConfig? {
        var candidates: [SharedAppConfig] = []
        for url in getSharedFileUrls() {
            if FileManager.default.fileExists(atPath: url.path),
               let data = try? Data(contentsOf: url),
               let config = try? JSONDecoder().decode(SharedAppConfig.self, from: data) {
                candidates.append(config)
            }
        }
        return candidates.max(by: { $0.lastUpdated < $1.lastUpdated })
    }
    
    /// 将单份配置同步写入所有 AppGroup UserDefaults、Standard UserDefaults 与共享 JSON 文件
    static func writeConfigToAllStores(_ config: SharedAppConfig) {
        let birthTs = config.birthDateTimestamp
        let togetherTs = config.togetherDateTimestamp ?? 0
        let themeRaw = config.themeStyleRaw ?? AppThemeStyle.starlight.rawValue
        let onboarded = config.hasCompletedOnboarding ?? false
        let countdownsData = try? JSONEncoder().encode(config.customCountdowns ?? [])
        
        for group in appGroupCandidates {
            if let ud = UserDefaults(suiteName: group) {
                ud.set(birthTs, forKey: Keys.birthDate)
                ud.set(config.targetAge, forKey: Keys.targetAge)
                ud.set(config.userName, forKey: Keys.userName)
                ud.set(config.customMotto, forKey: Keys.customMotto)
                ud.set(config.isTogetherEnabled, forKey: Keys.isTogetherEnabled)
                ud.set(togetherTs, forKey: Keys.togetherDate)
                ud.set(config.partnerName, forKey: Keys.partnerName)
                ud.set(themeRaw, forKey: Keys.themeStyle)
                ud.set(onboarded, forKey: Keys.hasCompletedOnboarding)
                if let countdownsData { ud.set(countdownsData, forKey: Keys.customCountdowns) }
                ud.set(config.lastUpdated, forKey: Keys.lastUpdated)
            }
        }
        
        let standardDefaults = UserDefaults.standard
        standardDefaults.set(birthTs, forKey: Keys.birthDate)
        standardDefaults.set(config.targetAge, forKey: Keys.targetAge)
        standardDefaults.set(config.userName, forKey: Keys.userName)
        standardDefaults.set(config.customMotto, forKey: Keys.customMotto)
        standardDefaults.set(config.isTogetherEnabled, forKey: Keys.isTogetherEnabled)
        standardDefaults.set(togetherTs, forKey: Keys.togetherDate)
        standardDefaults.set(config.partnerName, forKey: Keys.partnerName)
        standardDefaults.set(themeRaw, forKey: Keys.themeStyle)
        standardDefaults.set(onboarded, forKey: Keys.hasCompletedOnboarding)
        if let countdownsData { standardDefaults.set(countdownsData, forKey: Keys.customCountdowns) }
        standardDefaults.set(config.lastUpdated, forKey: Keys.lastUpdated)
        
        saveSharedConfigToFile(config)
    }
    
    /// 聚合所有存储源（JSON 文件 / AppGroup UserDefaults / Standard UserDefaults），按 lastUpdated 裁决最新快照
    static func resolveLatestConfig() -> SharedAppConfig {
        let fileConfig = loadSharedConfigFromFile()
        let standardDefaults = UserDefaults.standard
        
        var bestBirth: Double = 0
        var bestTargetAge: Int = 0
        var bestName: String? = nil
        var bestMotto: String? = nil
        var bestTogetherEnabled: Bool? = nil
        var bestTogetherTs: Double = 0
        var bestPartner: String? = nil
        var bestTheme: String? = nil
        var bestOnboarded: Bool? = nil
        var bestCountdowns: [CustomCountdownEvent]? = nil
        var bestUpdated: Double = 0
        var bestSource: String? = nil
        
        if let cfg = fileConfig {
            bestBirth = cfg.birthDateTimestamp
            bestTargetAge = cfg.targetAge
            bestName = cfg.userName
            bestMotto = cfg.customMotto
            bestTogetherEnabled = cfg.isTogetherEnabled
            bestTogetherTs = cfg.togetherDateTimestamp ?? 0
            bestPartner = cfg.partnerName
            bestTheme = cfg.themeStyleRaw
            bestOnboarded = cfg.hasCompletedOnboarding
            bestCountdowns = cfg.customCountdowns
            bestUpdated = cfg.lastUpdated
            bestSource = cfg.source ?? ConfigSyncSource.app.rawValue
        }
        
        var stores: [UserDefaults] = []
        for group in appGroupCandidates {
            if let ud = UserDefaults(suiteName: group) {
                stores.append(ud)
            }
        }
        stores.append(standardDefaults)
        
        for ud in stores {
            let udUpdated = ud.double(forKey: Keys.lastUpdated)
            let udBirth = ud.double(forKey: Keys.birthDate)
            if udUpdated > bestUpdated || (bestUpdated == 0 && udBirth > 0) {
                if udBirth > 0 { bestBirth = udBirth }
                let age = ud.integer(forKey: Keys.targetAge)
                if (40...120).contains(age) { bestTargetAge = age }
                if let n = ud.string(forKey: Keys.userName), !n.isEmpty { bestName = n }
                if let m = ud.string(forKey: Keys.customMotto), !m.isEmpty { bestMotto = m }
                if ud.object(forKey: Keys.isTogetherEnabled) != nil {
                    bestTogetherEnabled = ud.bool(forKey: Keys.isTogetherEnabled)
                }
                let tTs = ud.double(forKey: Keys.togetherDate)
                if tTs > 0 { bestTogetherTs = tTs }
                if let p = ud.string(forKey: Keys.partnerName), !p.isEmpty { bestPartner = p }
                if let th = ud.string(forKey: Keys.themeStyle), !th.isEmpty { bestTheme = th }
                if ud.object(forKey: Keys.hasCompletedOnboarding) != nil {
                    bestOnboarded = ud.bool(forKey: Keys.hasCompletedOnboarding)
                }
                if let data = ud.data(forKey: Keys.customCountdowns),
                   let decoded = try? JSONDecoder().decode([CustomCountdownEvent].self, from: data) {
                    bestCountdowns = decoded
                }
                if udUpdated > bestUpdated { bestUpdated = udUpdated }
            }
        }
        
        let resolvedBirth: Double = {
            if bestBirth > 0 { return bestBirth }
            var comp = DateComponents()
            comp.year = 2000
            comp.month = 1
            comp.day = 1
            return (Calendar.current.date(from: comp) ?? Date()).timeIntervalSince1970
        }()
        
        return SharedAppConfig(
            birthDateTimestamp: resolvedBirth,
            targetAge: (40...120).contains(bestTargetAge) ? bestTargetAge : 80,
            userName: bestName ?? "探索者",
            customMotto: bestMotto ?? "向死而生，活在当下每一个瞬间。",
            isTogetherEnabled: bestTogetherEnabled ?? true,
            togetherDateTimestamp: bestTogetherTs > 0 ? bestTogetherTs : nil,
            partnerName: bestPartner ?? "TA",
            themeStyleRaw: bestTheme ?? AppThemeStyle.starlight.rawValue,
            hasCompletedOnboarding: bestOnboarded ?? (bestBirth > 0),
            customCountdowns: bestCountdowns ?? [],
            lastUpdated: bestUpdated,
            source: bestSource
        )
    }
}

/// 解析后的单次共享输入（避免在 Widget timeline 循环中重复读取磁盘与 UserDefaults）
struct SharedResolvedInput {
    let birthDate: Date
    let targetAge: Int
    let isTogetherEnabled: Bool
    let togetherDate: Date?
    let partnerName: String
    let theme: AppThemeStyle
    let customCountdowns: [CustomCountdownEvent]
    let lastUpdated: Double
}

/// 统一读取共享快照（供可配置小组件使用，严格执行「组件级 Intent 覆盖 > 全局共享配置」）
enum SharedSnapshotReader {
    static func loadResolvedInput(
        customTogetherDateRaw: String? = nil,
        customPartnerName: String? = nil,
        asOf fallbackDate: Date = Date()
    ) -> SharedResolvedInput {
        let cfg = AppSettings.resolveLatestConfig()
        
        let resolvedBirthDate = Date(timeIntervalSince1970: cfg.birthDateTimestamp)
        let resolvedTargetAge = (40...120).contains(cfg.targetAge) ? cfg.targetAge : 80
        
        let parsedCustomTogether = customTogetherDateRaw.flatMap { LifeCalculator.parseFlexibleDate($0) }
        let resolvedTogetherDate: Date? = {
            if let custom = parsedCustomTogether {
                return custom
            }
            if let ts = cfg.togetherDateTimestamp, ts > 0 {
                return Date(timeIntervalSince1970: ts)
            }
            return nil
        }()
        
        let resolvedTogetherEnabled: Bool = {
            if parsedCustomTogether != nil {
                return true
            }
            return cfg.isTogetherEnabled
        }()
        
        let resolvedPartnerName: String = {
            if let custom = customPartnerName?.trimmingCharacters(in: .whitespacesAndNewlines), !custom.isEmpty {
                return custom
            }
            if !cfg.partnerName.isEmpty {
                return cfg.partnerName
            }
            return "TA"
        }()
        
        let resolvedTheme = cfg.themeStyleRaw.flatMap { AppThemeStyle(rawValue: $0) } ?? .starlight
        
        return SharedResolvedInput(
            birthDate: resolvedBirthDate,
            targetAge: resolvedTargetAge,
            isTogetherEnabled: resolvedTogetherEnabled,
            togetherDate: resolvedTogetherDate,
            partnerName: resolvedPartnerName,
            theme: resolvedTheme,
            customCountdowns: cfg.customCountdowns ?? [],
            lastUpdated: cfg.lastUpdated
        )
    }
    
    static func loadCurrentSnapshot(
        customTogetherDateRaw: String? = nil,
        customPartnerName: String? = nil,
        asOf date: Date = Date()
    ) -> LifeProgressSnapshot {
        let input = loadResolvedInput(
            customTogetherDateRaw: customTogetherDateRaw,
            customPartnerName: customPartnerName,
            asOf: date
        )
        return LifeCalculator.calculate(
            birthDate: input.birthDate,
            targetAge: input.targetAge,
            isTogetherEnabled: input.isTogetherEnabled,
            togetherDate: input.togetherDate,
            partnerName: input.partnerName,
            asOf: date
        )
    }
    
    static func loadThemeStyle() -> AppThemeStyle {
        loadResolvedInput().theme
    }
}
