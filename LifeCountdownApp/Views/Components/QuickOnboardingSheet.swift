import SwiftUI

/// 首次打开 App 的 10 秒极简玻璃引导卡
struct QuickOnboardingSheet: View {
    @ObservedObject var settings = AppSettings.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var draftBirthDate: Date
    @State private var draftTargetAge: Int
    @State private var draftTogetherEnabled: Bool
    @State private var draftTogetherDate: Date
    @State private var draftPartnerName: String
    @State private var saveFeedbackCount = 0
    
    init() {
        let s = AppSettings.shared
        _draftBirthDate = State(initialValue: s.birthDate)
        _draftTargetAge = State(initialValue: s.targetAge)
        _draftTogetherEnabled = State(initialValue: s.isTogetherEnabled)
        _draftTogetherDate = State(initialValue: s.togetherDate)
        _draftPartnerName = State(initialValue: s.partnerName)
    }
    
    private var theme: AppThemeStyle {
        settings.themeStyle
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                StarlightAmbientBackground(theme: theme)
                
                ScrollView {
                    VStack(spacing: 20) {
                        // 顶部极简问候
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(theme.primaryGlow.opacity(0.20))
                                    .frame(width: 64, height: 64)
                                Image(systemName: "hourglass")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(theme.accentColor)
                            }
                            
                            Text("10 秒设定你的时间坐标")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            Text("设置后主屏幕与全部桌面小组件将立即同步")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.65))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 8)
                        
                        // 1. 出生日期 & 预期寿命
                        VStack(spacing: 14) {
                            DatePicker(
                                "出生日期",
                                selection: $draftBirthDate,
                                in: ...Date(),
                                displayedComponents: [.date]
                            )
                            .foregroundColor(.white)
                            
                            Divider().background(Color.white.opacity(0.14))
                            
                            Stepper(value: $draftTargetAge, in: 40...120) {
                                HStack {
                                    Text("预期寿命目标")
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text("\(draftTargetAge) 岁")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                        .foregroundColor(theme.accentColor)
                                }
                            }
                        }
                        .padding(16)
                        .liquidGlassCard(cornerRadius: 20, tint: theme.glassTint)
                        
                        // 2. 可选相伴日
                        VStack(spacing: 14) {
                            Toggle(isOn: $draftTogetherEnabled.animation(.spring(response: 0.35))) {
                                HStack(spacing: 8) {
                                    Image(systemName: "heart.fill")
                                        .foregroundColor(theme.primaryGlow)
                                    Text("同时记录相伴纪念日（可选）")
                                        .font(.system(size: 14.5, weight: .medium))
                                        .foregroundColor(.white)
                                }
                            }
                            .tint(theme.primaryGlow)
                            
                            if draftTogetherEnabled {
                                Divider().background(Color.white.opacity(0.14))
                                
                                DatePicker(
                                    "在一起起始日",
                                    selection: $draftTogetherDate,
                                    in: ...Date(),
                                    displayedComponents: [.date]
                                )
                                .foregroundColor(.white)
                                
                                HStack {
                                    Text("TA 的称呼")
                                        .foregroundColor(.white.opacity(0.85))
                                    Spacer()
                                    TextField("例如：TA、宝贝", text: $draftPartnerName)
                                        .multilineTextAlignment(.trailing)
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .padding(16)
                        .liquidGlassCard(cornerRadius: 20, tint: draftTogetherEnabled ? theme.primaryGlow.opacity(0.14) : theme.glassTint)
                        
                        // 3. 保存并刷新按钮
                        Button(action: saveAndStart) {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                Text("完成并同步小组件")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .liquidGlassCapsule(tint: theme.primaryGlow.opacity(0.35), interactive: true)
                        }
                        .buttonStyle(ApplePressButtonStyle())
                        .sensoryFeedback(.success, trigger: saveFeedbackCount)
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("稍后设置") {
                        settings.hasCompletedOnboarding = true
                        dismiss()
                    }
                    .foregroundColor(.white.opacity(0.70))
                }
            }
        }
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled()
    }
    
    private func saveAndStart() {
        settings.birthDate = draftBirthDate
        settings.targetAge = draftTargetAge
        settings.isTogetherEnabled = draftTogetherEnabled
        settings.togetherDate = draftTogetherDate
        let trimmedPartner = draftPartnerName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedPartner.isEmpty {
            settings.partnerName = trimmedPartner
        }
        settings.hasCompletedOnboarding = true
        settings.persistAll()
        saveFeedbackCount += 1
        dismiss()
    }
}
