import Foundation
import WidgetKit
import Combine

/// 共享存储配置数据结构（用于主 App 与 WidgetExtension 物理文件直接共享）
struct SharedAppConfig: Codable {
    var birthDateTimestamp: Double
    var targetAge: Int
    var userName: String
    var customMotto: String
    var isTogetherEnabled: Bool
    var togetherDateTimestamp: Double?
    var partnerName: String
    var themeStyleRaw: String?
    var hasCompletedOnboarding: Bool?
    var lastUpdated: Double
}

/// 用户全局偏好配置与小组件共享数据管理器
final class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    static let defaultAppGroup = "group.com.lifecountdown.app"
    private static let configFileName = "life_config.json"
    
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
    
    /// 获取当前可能存在的所有 AppGroup 标识符候选（兼容个人免费证书侧载重命名 BundleID 的情况）
    static var appGroupCandidates: [String] {
        var candidates = [defaultAppGroup]
        
        // 1. 动态从签名 provision 中读取真实的 App Group
        let provisionGroups = detectAppGroupsFromProvision()
        for g in provisionGroups where !candidates.contains(g) {
            candidates.append(g)
        }
        
        // 2. 基于当前实际 BundleID 推断候选 Group
        if let bundleId = Bundle.main.bundleIdentifier {
            let cleanId = bundleId.replacingOccurrences(of: ".LifeWidget", with: "")
            let customGroup = "group.\(cleanId)"
            if !candidates.contains(customGroup) {
                candidates.append(customGroup)
            }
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
    }
    
    @Published var birthDate: Date {
        didSet { persistAll() }
    }
    
    @Published var targetAge: Int {
        didSet { persistAll() }
    }
    
    @Published var userName: String {
        didSet { persistAll() }
    }
    
    @Published var customMotto: String {
        didSet { persistAll() }
    }
    
    @Published var isTogetherEnabled: Bool {
        didSet { persistAll() }
    }
    
    @Published var togetherDate: Date {
        didSet { persistAll() }
    }
    
    @Published var partnerName: String {
        didSet { persistAll() }
    }
    
    @Published var themeStyleRaw: String {
        didSet { persistAll() }
    }
    
    @Published var hasCompletedOnboarding: Bool {
        didSet { persistAll() }
    }
    
    var themeStyle: AppThemeStyle {
        get { AppThemeStyle(rawValue: themeStyleRaw) ?? .starlight }
        set { themeStyleRaw = newValue.rawValue }
    }
    
    init() {
        // 1. 优先从共享物理文件加载配置
        if let config = AppSettings.loadSharedConfigFromFile() {
            self.birthDate = Date(timeIntervalSince1970: config.birthDateTimestamp)
            self.targetAge = config.targetAge
            self.userName = config.userName
            self.customMotto = config.customMotto
            self.isTogetherEnabled = config.isTogetherEnabled
            if let ts = config.togetherDateTimestamp, ts > 0 {
                self.togetherDate = Date(timeIntervalSince1970: ts)
            } else {
                var comp = DateComponents()
                comp.year = 2025
                comp.month = 7
                comp.day = 6
                self.togetherDate = Calendar.current.date(from: comp) ?? Date()
            }
            self.partnerName = config.partnerName
            self.themeStyleRaw = config.themeStyleRaw ?? AppThemeStyle.starlight.rawValue
            self.hasCompletedOnboarding = config.hasCompletedOnboarding ?? true
            return
        }
        
        // 2. 尝试从各个候选 AppGroup UserDefaults 或 Standard 读取
        var loadedBirth: Double = 0
        var loadedTargetAge: Int = 0
        var loadedName: String? = nil
        var loadedMotto: String? = nil
        var loadedTogetherEnabled: Bool? = nil
        var loadedTogetherTs: Double = 0
        var loadedPartner: String? = nil
        
        for group in AppSettings.appGroupCandidates {
            if let ud = UserDefaults(suiteName: group) {
                if loadedBirth == 0 { loadedBirth = ud.double(forKey: Keys.birthDate) }
                if loadedTargetAge == 0 { loadedTargetAge = ud.integer(forKey: Keys.targetAge) }
                if loadedName == nil { loadedName = ud.string(forKey: Keys.userName) }
                if loadedMotto == nil { loadedMotto = ud.string(forKey: Keys.customMotto) }
                if loadedTogetherEnabled == nil && ud.object(forKey: Keys.isTogetherEnabled) != nil {
                    loadedTogetherEnabled = ud.bool(forKey: Keys.isTogetherEnabled)
                }
                if loadedTogetherTs == 0 { loadedTogetherTs = ud.double(forKey: Keys.togetherDate) }
                if loadedPartner == nil { loadedPartner = ud.string(forKey: Keys.partnerName) }
            }
        }
        
        // Standard defaults
        if loadedBirth == 0 { loadedBirth = standardDefaults.double(forKey: Keys.birthDate) }
        if loadedTargetAge == 0 { loadedTargetAge = standardDefaults.integer(forKey: Keys.targetAge) }
        if loadedName == nil { loadedName = standardDefaults.string(forKey: Keys.userName) }
        if loadedMotto == nil { loadedMotto = standardDefaults.string(forKey: Keys.customMotto) }
        if loadedTogetherEnabled == nil && standardDefaults.object(forKey: Keys.isTogetherEnabled) != nil {
            loadedTogetherEnabled = standardDefaults.bool(forKey: Keys.isTogetherEnabled)
        }
        if loadedTogetherTs == 0 { loadedTogetherTs = standardDefaults.double(forKey: Keys.togetherDate) }
        if loadedPartner == nil { loadedPartner = standardDefaults.string(forKey: Keys.partnerName) }
        
        if loadedBirth > 0 {
            self.birthDate = Date(timeIntervalSince1970: loadedBirth)
        } else {
            var components = DateComponents()
            components.year = 2000
            components.month = 1
            components.day = 1
            self.birthDate = Calendar.current.date(from: components) ?? Date()
        }
        
        self.targetAge = loadedTargetAge > 0 ? loadedTargetAge : 80
        self.userName = loadedName ?? "探索者"
        self.customMotto = loadedMotto ?? "向死而生，活在当下每一个瞬间。"
        self.isTogetherEnabled = loadedTogetherEnabled ?? true
        
        if loadedTogetherTs > 0 {
            self.togetherDate = Date(timeIntervalSince1970: loadedTogetherTs)
        } else {
            var comp = DateComponents()
            comp.year = 2025
            comp.month = 7
            comp.day = 6
            self.togetherDate = Calendar.current.date(from: comp) ?? Date()
        }
        
        self.partnerName = loadedPartner ?? "TA"
        
        var loadedThemeRaw: String? = nil
        for group in AppSettings.appGroupCandidates {
            if loadedThemeRaw == nil, let ud = UserDefaults(suiteName: group) {
                loadedThemeRaw = ud.string(forKey: Keys.themeStyle)
            }
        }
        if loadedThemeRaw == nil {
            loadedThemeRaw = standardDefaults.string(forKey: Keys.themeStyle)
        }
        self.themeStyleRaw = loadedThemeRaw ?? AppThemeStyle.starlight.rawValue
        
        var loadedOnboarding: Bool? = nil
        for group in AppSettings.appGroupCandidates {
            if loadedOnboarding == nil, let ud = UserDefaults(suiteName: group),
               ud.object(forKey: Keys.hasCompletedOnboarding) != nil {
                loadedOnboarding = ud.bool(forKey: Keys.hasCompletedOnboarding)
            }
        }
        if loadedOnboarding == nil, standardDefaults.object(forKey: Keys.hasCompletedOnboarding) != nil {
            loadedOnboarding = standardDefaults.bool(forKey: Keys.hasCompletedOnboarding)
        }
        // 若是全新安装（既无明确标记又未设置过自定义生日），默认 false 触发 10 秒极简引导
        self.hasCompletedOnboarding = loadedOnboarding ?? (loadedBirth > 0)
        
        persistAll()
    }
    
    /// 保存并强力广播刷新小组件
    func persistAll() {
        let birthTs = birthDate.timeIntervalSince1970
        let togetherTs = togetherDate.timeIntervalSince1970
        
        // 1. 写入所有可用的 AppGroup UserDefaults
        for group in AppSettings.appGroupCandidates {
            if let ud = UserDefaults(suiteName: group) {
                ud.set(birthTs, forKey: Keys.birthDate)
                ud.set(targetAge, forKey: Keys.targetAge)
                ud.set(userName, forKey: Keys.userName)
                ud.set(customMotto, forKey: Keys.customMotto)
                ud.set(isTogetherEnabled, forKey: Keys.isTogetherEnabled)
                ud.set(togetherTs, forKey: Keys.togetherDate)
                ud.set(partnerName, forKey: Keys.partnerName)
                ud.set(themeStyleRaw, forKey: Keys.themeStyle)
                ud.set(hasCompletedOnboarding, forKey: Keys.hasCompletedOnboarding)
                ud.synchronize()
            }
        }
        
        // 2. 写入 Standard UserDefaults
        standardDefaults.set(birthTs, forKey: Keys.birthDate)
        standardDefaults.set(targetAge, forKey: Keys.targetAge)
        standardDefaults.set(userName, forKey: Keys.userName)
        standardDefaults.set(customMotto, forKey: Keys.customMotto)
        standardDefaults.set(isTogetherEnabled, forKey: Keys.isTogetherEnabled)
        standardDefaults.set(togetherTs, forKey: Keys.togetherDate)
        standardDefaults.set(partnerName, forKey: Keys.partnerName)
        standardDefaults.set(themeStyleRaw, forKey: Keys.themeStyle)
        standardDefaults.set(hasCompletedOnboarding, forKey: Keys.hasCompletedOnboarding)
        standardDefaults.synchronize()
        
        // 3. 写入 AppGroup 共享磁盘文件
        let config = SharedAppConfig(
            birthDateTimestamp: birthTs,
            targetAge: targetAge,
            userName: userName,
            customMotto: customMotto,
            isTogetherEnabled: isTogetherEnabled,
            togetherDateTimestamp: togetherTs,
            partnerName: partnerName,
            themeStyleRaw: themeStyleRaw,
            hasCompletedOnboarding: hasCompletedOnboarding,
            lastUpdated: Date().timeIntervalSince1970
        )
        AppSettings.saveSharedConfigToFile(config)
        
        // 4. 立即请求重载所有 Widget 时间轴
        notifyWidgetReload()
    }
    
    func notifyWidgetReload() {
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    /// 计算从相伴起始日到指定日期的自然日天数
    func calculatedTogetherDays(asOf date: Date = Date()) -> Int {
        let cal = Calendar.current
        let startOfTogether = cal.startOfDay(for: togetherDate)
        let startOfCurrent = cal.startOfDay(for: date)
        let diff = cal.dateComponents([.day], from: startOfTogether, to: startOfCurrent).day ?? 0
        return max(0, diff)
    }
    
    // MARK: - 跨进程物理文件直接读写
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
        for url in getSharedFileUrls() {
            if FileManager.default.fileExists(atPath: url.path),
               let data = try? Data(contentsOf: url),
               let config = try? JSONDecoder().decode(SharedAppConfig.self, from: data) {
                return config
            }
        }
        return nil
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
}

/// 统一读取共享快照（供可配置小组件使用）
enum SharedSnapshotReader {
    static func loadResolvedInput(
        customTogetherDateRaw: String? = nil,
        customPartnerName: String? = nil,
        asOf fallbackDate: Date = Date()
    ) -> SharedResolvedInput {
        let sharedConfig = AppSettings.loadSharedConfigFromFile()
        
        var udBirth: Double = 0
        var udTargetAge: Int = 0
        var udTogetherEnabled: Bool? = nil
        var udTogetherTs: Double = 0
        var udPartner: String? = nil
        var udThemeRaw: String? = sharedConfig?.themeStyleRaw
        
        for group in AppSettings.appGroupCandidates {
            if let ud = UserDefaults(suiteName: group) {
                if udBirth == 0 { udBirth = ud.double(forKey: AppSettings.Keys.birthDate) }
                if udTargetAge == 0 { udTargetAge = ud.integer(forKey: AppSettings.Keys.targetAge) }
                if udTogetherEnabled == nil && ud.object(forKey: AppSettings.Keys.isTogetherEnabled) != nil {
                    udTogetherEnabled = ud.bool(forKey: AppSettings.Keys.isTogetherEnabled)
                }
                if udTogetherTs == 0 { udTogetherTs = ud.double(forKey: AppSettings.Keys.togetherDate) }
                if udPartner == nil { udPartner = ud.string(forKey: AppSettings.Keys.partnerName) }
                if udThemeRaw == nil { udThemeRaw = ud.string(forKey: AppSettings.Keys.themeStyle) }
            }
        }
        
        let standardDefaults = UserDefaults.standard
        if udBirth == 0 { udBirth = standardDefaults.double(forKey: AppSettings.Keys.birthDate) }
        if udTargetAge == 0 { udTargetAge = standardDefaults.integer(forKey: AppSettings.Keys.targetAge) }
        if udTogetherEnabled == nil && standardDefaults.object(forKey: AppSettings.Keys.isTogetherEnabled) != nil {
            udTogetherEnabled = standardDefaults.bool(forKey: AppSettings.Keys.isTogetherEnabled)
        }
        if udTogetherTs == 0 { udTogetherTs = standardDefaults.double(forKey: AppSettings.Keys.togetherDate) }
        if udPartner == nil { udPartner = standardDefaults.string(forKey: AppSettings.Keys.partnerName) }
        if udThemeRaw == nil { udThemeRaw = standardDefaults.string(forKey: AppSettings.Keys.themeStyle) }
        
        let resolvedBirthDate: Date = {
            if let cfg = sharedConfig, cfg.birthDateTimestamp > 0 {
                return Date(timeIntervalSince1970: cfg.birthDateTimestamp)
            }
            if udBirth > 0 {
                return Date(timeIntervalSince1970: udBirth)
            }
            var comp = DateComponents()
            comp.year = 2000
            comp.month = 1
            comp.day = 1
            return Calendar.current.date(from: comp) ?? fallbackDate
        }()
        
        let resolvedTargetAge: Int = {
            if let cfg = sharedConfig, (40...120).contains(cfg.targetAge) {
                return cfg.targetAge
            }
            if (40...120).contains(udTargetAge) {
                return udTargetAge
            }
            return 80
        }()
        
        let parsedCustomTogether = customTogetherDateRaw.flatMap { LifeCalculator.parseFlexibleDate($0) }
        let resolvedTogetherDate: Date? = {
            if let custom = parsedCustomTogether {
                return custom
            }
            if let cfg = sharedConfig, let ts = cfg.togetherDateTimestamp, ts > 0 {
                return Date(timeIntervalSince1970: ts)
            }
            if udTogetherTs > 0 {
                return Date(timeIntervalSince1970: udTogetherTs)
            }
            return nil
        }()
        
        let resolvedTogetherEnabled: Bool = {
            if parsedCustomTogether != nil {
                return true
            }
            if let cfg = sharedConfig {
                return cfg.isTogetherEnabled
            }
            return udTogetherEnabled ?? (resolvedTogetherDate != nil)
        }()
        
        let resolvedPartnerName: String = {
            if let custom = customPartnerName?.trimmingCharacters(in: .whitespacesAndNewlines), !custom.isEmpty {
                return custom
            }
            if let cfg = sharedConfig, !cfg.partnerName.isEmpty {
                return cfg.partnerName
            }
            if let up = udPartner, !up.isEmpty {
                return up
            }
            return "TA"
        }()
        
        let resolvedTheme = udThemeRaw.flatMap { AppThemeStyle(rawValue: $0) } ?? .starlight
        
        return SharedResolvedInput(
            birthDate: resolvedBirthDate,
            targetAge: resolvedTargetAge,
            isTogetherEnabled: resolvedTogetherEnabled,
            togetherDate: resolvedTogetherDate,
            partnerName: resolvedPartnerName,
            theme: resolvedTheme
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
