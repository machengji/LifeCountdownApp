import SwiftUI

/// 应用视觉主题风格（主 App 与小组件共享）
enum AppThemeStyle: String, CaseIterable, Codable, Identifiable {
    case starlight = "starlight"
    case obsidian = "obsidian"
    case aurora = "aurora"
    case amber = "amber"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .starlight: return "星曜流光"
        case .obsidian: return "黑曜液态"
        case .aurora: return "极光薄雾"
        case .amber: return "琥珀暖阳"
        }
    }
    
    var subtitle: String {
        switch self {
        case .starlight: return "深空蓝紫 · 玫瑰琥珀光晕"
        case .obsidian: return "极简曜石 · 冰蓝银霜折射"
        case .aurora: return "深邃青墨 · 翡翠流光"
        case .amber: return "暖夜金褐 · 琥珀珊瑚微光"
        }
    }
    
    var backgroundColors: [Color] {
        switch self {
        case .starlight:
            return [
                Color(red: 0.05, green: 0.06, blue: 0.11),
                Color(red: 0.09, green: 0.10, blue: 0.18)
            ]
        case .obsidian:
            return [
                Color(red: 0.04, green: 0.04, blue: 0.06),
                Color(red: 0.08, green: 0.09, blue: 0.12)
            ]
        case .aurora:
            return [
                Color(red: 0.03, green: 0.08, blue: 0.10),
                Color(red: 0.05, green: 0.13, blue: 0.16)
            ]
        case .amber:
            return [
                Color(red: 0.09, green: 0.06, blue: 0.04),
                Color(red: 0.15, green: 0.09, blue: 0.06)
            ]
        }
    }
    
    var primaryGlow: Color {
        switch self {
        case .starlight: return Color(red: 1.0, green: 0.35, blue: 0.58)
        case .obsidian: return Color(red: 0.45, green: 0.72, blue: 1.0)
        case .aurora: return Color(red: 0.22, green: 0.90, blue: 0.75)
        case .amber: return Color(red: 1.0, green: 0.65, blue: 0.20)
        }
    }
    
    var secondaryGlow: Color {
        switch self {
        case .starlight: return Color(red: 1.0, green: 0.68, blue: 0.20)
        case .obsidian: return Color(red: 0.78, green: 0.85, blue: 0.98)
        case .aurora: return Color(red: 0.32, green: 0.68, blue: 1.0)
        case .amber: return Color(red: 1.0, green: 0.38, blue: 0.42)
        }
    }
    
    var accentColor: Color {
        switch self {
        case .starlight: return Color(red: 1.0, green: 0.68, blue: 0.22)
        case .obsidian: return Color(red: 0.55, green: 0.80, blue: 1.0)
        case .aurora: return Color(red: 0.28, green: 0.90, blue: 0.76)
        case .amber: return Color(red: 1.0, green: 0.70, blue: 0.25)
        }
    }
    
    var glassTint: Color {
        primaryGlow.opacity(0.14)
    }
}

/// 液态玻璃环境光影背景（让 iOS 26+ Liquid Glass 与磨砂玻璃产生通透折射感）
struct StarlightAmbientBackground: View {
    var theme: AppThemeStyle = .starlight
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: theme.backgroundColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            RadialGradient(
                colors: [theme.primaryGlow.opacity(0.20), Color.clear],
                center: .topTrailing,
                startRadius: 12,
                endRadius: 340
            )
            
            RadialGradient(
                colors: [theme.secondaryGlow.opacity(0.16), Color.clear],
                center: .bottomLeading,
                startRadius: 20,
                endRadius: 320
            )
        }
        .ignoresSafeArea()
    }
}

/// 液态玻璃卡片修饰符：iOS 26+ 使用原生 .glassEffect，低版本 SDK/系统保持高光磨砂玻璃质感
struct LiquidGlassCardModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let cornerRadius: CGFloat
    let tint: Color?
    let interactive: Bool
    
    func body(content: Content) -> some View {
        if reduceTransparency {
            solidFallbackGlass(content: content)
        } else {
            #if compiler(>=6.2)
            if #available(iOS 26.0, *) {
                let baseGlass: Glass = {
                    if let tint = tint {
                        return interactive ? .regular.tint(tint).interactive() : .regular.tint(tint)
                    } else {
                        return interactive ? .regular.interactive() : .regular
                    }
                }()
                content
                    .glassEffect(baseGlass, in: .rect(cornerRadius: cornerRadius))
            } else {
                fallbackGlass(content: content)
            }
            #else
            fallbackGlass(content: content)
            #endif
        }
    }
    
    @ViewBuilder
    private func solidFallbackGlass(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(red: 0.10, green: 0.11, blue: 0.16).opacity(0.94))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.24), lineWidth: 1.0)
                    )
            )
    }
    
    @ViewBuilder
    private func fallbackGlass(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    if let tint = tint {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(tint.opacity(0.22))
                    }
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.28),
                                    Color.white.opacity(0.08),
                                    Color.white.opacity(0.14)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.9
                        )
                }
            )
            .shadow(color: Color.black.opacity(0.22), radius: 12, x: 0, y: 6)
    }
}

/// 液态玻璃胶囊修饰符（用于按钮、标签与状态条）
struct LiquidGlassCapsuleModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let tint: Color?
    let interactive: Bool
    
    func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(
                    Capsule()
                        .fill(Color(red: 0.12, green: 0.13, blue: 0.19).opacity(0.95))
                        .overlay(
                            Capsule()
                                .strokeBorder(Color.white.opacity(0.28), lineWidth: 1.0)
                        )
                )
        } else {
            #if compiler(>=6.2)
            if #available(iOS 26.0, *) {
                let baseGlass: Glass = {
                    if let tint = tint {
                        return interactive ? .regular.tint(tint).interactive() : .regular.tint(tint)
                    } else {
                        return interactive ? .regular.interactive() : .regular
                    }
                }()
                content
                    .glassEffect(baseGlass, in: .capsule)
            } else {
                fallbackCapsule(content: content)
            }
            #else
            fallbackCapsule(content: content)
            #endif
        }
    }
    
    @ViewBuilder
    private func fallbackCapsule(content: Content) -> some View {
        content
            .background(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Capsule()
                            .fill((tint ?? .clear).opacity(0.18))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(Color.white.opacity(0.22), lineWidth: 0.8)
                    )
            )
    }
}

/// 液态玻璃流体融合容器（iOS 26+ 原生 GlassEffectContainer，旧版直通渲染）
struct LiquidGlassGroup<Content: View>: View {
    let spacing: CGFloat
    @ViewBuilder let content: () -> Content
    
    init(spacing: CGFloat = 12, @ViewBuilder content: @escaping () -> Content) {
        self.spacing = spacing
        self.content = content
    }
    
    var body: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content()
            }
        } else {
            content()
        }
        #else
        content()
        #endif
    }
}

extension View {
    func liquidGlassCard(
        cornerRadius: CGFloat = 20,
        tint: Color? = nil,
        interactive: Bool = false
    ) -> some View {
        self.modifier(LiquidGlassCardModifier(cornerRadius: cornerRadius, tint: tint, interactive: interactive))
    }
    
    func liquidGlassCapsule(
        tint: Color? = nil,
        interactive: Bool = false
    ) -> some View {
        self.modifier(LiquidGlassCapsuleModifier(tint: tint, interactive: interactive))
    }
    
    /// WidgetKit 专用安全光学玻璃卡片修饰符（不调用 .glassEffect()，100% 稳定渲染）
    func widgetGlassCard(
        cornerRadius: CGFloat = 18,
        tint: Color? = nil
    ) -> some View {
        self.modifier(WidgetGlassCardModifier(cornerRadius: cornerRadius, tint: tint))
    }
    
    /// WidgetKit 专用安全光学玻璃胶囊修饰符（不调用 .glassEffect()，100% 稳定渲染）
    func widgetGlassCapsule(
        tint: Color? = nil
    ) -> some View {
        self.modifier(WidgetGlassCapsuleModifier(tint: tint))
    }
}

/// WidgetKit 专用安全光学玻璃卡片修饰符（避免 SpringBoard 静态渲染管线丢弃图层）
struct WidgetGlassCardModifier: ViewModifier {
    let cornerRadius: CGFloat
    let tint: Color?
    
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                    
                    if let tint = tint {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [tint.opacity(0.20), Color.white.opacity(0.02)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.30),
                                    Color.white.opacity(0.06),
                                    Color.white.opacity(0.15)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.75
                        )
                }
            )
    }
}

/// 苹果级按压即时反馈按钮样式：在 Touch-Down 瞬间响应，使用临界阻尼弹簧回归
struct ApplePressButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(
                reduceMotion ? .easeOut(duration: 0.12) : .spring(response: 0.25, dampingFraction: 1.0),
                value: configuration.isPressed
            )
    }
}

/// WidgetKit 专用安全光学玻璃胶囊修饰符
struct WidgetGlassCapsuleModifier: ViewModifier {
    let tint: Color?
    
    func body(content: Content) -> some View {
        content
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.10))
                    .overlay(
                        Capsule()
                            .fill((tint ?? .clear).opacity(0.20))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(Color.white.opacity(0.24), lineWidth: 0.75)
                    )
            )
    }
}
