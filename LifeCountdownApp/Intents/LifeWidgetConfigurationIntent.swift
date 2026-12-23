import Foundation
import WidgetKit
import AppIntents

/// 小组件可配置视觉主题
enum WidgetThemeOption: String, AppEnum {
    case followApp = "followApp"
    case starlight = "starlight"
    case obsidian = "obsidian"
    case aurora = "aurora"
    case amber = "amber"
    
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "视觉主题"
    
    static var caseDisplayRepresentations: [WidgetThemeOption: DisplayRepresentation] = [
        .followApp: "跟随主 App 主题",
        .starlight: "星曜流光",
        .obsidian: "黑曜液态",
        .aurora: "极光薄雾",
        .amber: "琥珀暖阳"
    ]
    
    func resolvedTheme(fallback: AppThemeStyle? = nil) -> AppThemeStyle {
        switch self {
        case .followApp: return fallback ?? SharedSnapshotReader.loadThemeStyle()
        case .starlight: return .starlight
        case .obsidian: return .obsidian
        case .aurora: return .aurora
        case .amber: return .amber
        }
    }
}

/// 小组件可配置展示焦点
enum WidgetFocusMode: String, AppEnum {
    case balanced = "balanced"
    case lifeOnly = "lifeOnly"
    case togetherFocus = "togetherFocus"
    
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "展示焦点"
    
    static var caseDisplayRepresentations: [WidgetFocusMode: DisplayRepresentation] = [
        .balanced: "双核平衡（人生 + 相伴）",
        .lifeOnly: "专注人生倒计时",
        .togetherFocus: "专注相伴时光"
    ]
}

/// 长按小组件「编辑小组件」配置意图
struct LifeWidgetConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "自定义人生倒计时小组件"
    static var description = IntentDescription("自定义液态玻璃主题、展示焦点、箴言开关与相伴纪念日。")
    
    @Parameter(title: "视觉主题", default: .followApp)
    var theme: WidgetThemeOption
    
    @Parameter(title: "展示焦点", default: .balanced)
    var focusMode: WidgetFocusMode
    
    @Parameter(title: "显示哲学箴言", default: true)
    var showQuote: Bool
    
    @Parameter(title: "伴侣称呼（可选覆盖）")
    var customPartnerName: String?
    
    @Parameter(title: "相伴起始日 YYYY-MM-DD（可选覆盖）")
    var customTogetherDate: String?
}
