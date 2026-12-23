import SwiftUI

/// 个人设置、液态玻璃主题与小组件同步偏好页面（极致纯净版）
struct SettingsView: View {
    @ObservedObject var settings = AppSettings.shared
    @State private var showReloadSuccessAlert = false
    @State private var showHelpSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                StarlightAmbientBackground(theme: settings.themeStyle)
                
                Form {
                    // 1. 高频核心：出生日期与预期寿命
                    Section(header: Text("基础生命档案")) {
                        DatePicker(
                            "出生日期",
                            selection: $settings.birthDate,
                            in: ...Date(),
                            displayedComponents: [.date]
                        )
                        
                        Stepper(value: $settings.targetAge, in: 40...120) {
                            HStack {
                                Text("预期寿命目标")
                                Spacer()
                                Text("\(settings.targetAge) 岁")
                                    .foregroundColor(.white.opacity(0.75))
                            }
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                    
                    // 2. 高频核心：相伴时光
                    Section(header: Text("相伴时光"), footer: Text("修改后会自动同步至主屏与小组件；侧载安装也可直接长按桌面小组件点「编辑小组件」填入日期。")) {
                        Toggle("开启在一起纪念日", isOn: $settings.isTogetherEnabled)
                        
                        if settings.isTogetherEnabled {
                            DatePicker(
                                "在一起起始日",
                                selection: $settings.togetherDate,
                                in: ...Date(),
                                displayedComponents: [.date]
                            )
                            
                            HStack {
                                Text("已相伴时光")
                                Spacer()
                                Text("\(settings.calculatedTogetherDays()) 天")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(.pink)
                            }
                            
                            HStack {
                                Text("伴侣称呼")
                                Spacer()
                                TextField("例如：宝贝、亲爱的", text: $settings.partnerName)
                                    .multilineTextAlignment(.trailing)
                            }
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                    
                    // 3. 高频外观：液态玻璃视觉主题
                    Section(
                        header: Text("液态玻璃视觉主题"),
                        footer: Text("主 App 与桌面小组件（跟随主 App 主题时）同步生效。")
                    ) {
                        Picker("主题风格", selection: $settings.themeStyleRaw) {
                            ForEach(AppThemeStyle.allCases) { style in
                                Text("\(style.displayName) · \(style.subtitle)")
                                    .tag(style.rawValue)
                            }
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                    
                    // 4. 个性化表达
                    Section(header: Text("个性化表达")) {
                        HStack {
                            Text("我的称呼")
                            Spacer()
                            TextField("请输入昵称", text: $settings.userName)
                                .multilineTextAlignment(.trailing)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("人生座右铭")
                                .font(.system(size: 14))
                            TextField("写下一句激励自己的话", text: $settings.customMotto, axis: .vertical)
                                .lineLimit(2...4)
                                .foregroundColor(.white.opacity(0.72))
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                    
                    // 5. 小组件同步与使用指南
                    Section(header: Text("小组件同步与诊断")) {
                        let diag = settings.syncDiagnostics()
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(diag.isSharedContainerReady ? Color.green : Color.orange)
                                    .frame(width: 8, height: 8)
                                Text(diag.isSharedContainerReady ? "共享通道已打通" : "未检测到 App Group 共享容器")
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            if diag.isSharedContainerReady {
                                Text("容器：\(diag.activeContainerGroups.joined(separator: ", "))")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(.white.opacity(0.62))
                                if let override = diag.intentOverride, override.hasAnyOverride {
                                    Text("提示：检测到桌面小组件手动覆盖了【\(override.summaryDescription)】，该项会优先于主 App 设置。如需恢复联动，请长按小组件点「编辑小组件」清空覆盖。")
                                        .font(.system(size: 11.5))
                                        .foregroundColor(.yellow.opacity(0.90))
                                        .lineSpacing(2)
                                }
                            } else {
                                Text("当前签名证书未授权 App Group（常见于免费/全能签重签），主 App 与小组件沙盒隔离。请重新签名并勾选 App Groups，或长按桌面小组件点「编辑小组件」直接填入相伴日期。")
                                    .font(.system(size: 11.5))
                                    .foregroundColor(.orange.opacity(0.92))
                                    .lineSpacing(2)
                            }
                        }
                        .padding(.vertical, 4)
                        
                        Button(action: {
                            settings.persistAll(source: .app, reloadWidgets: true)
                            showReloadSuccessAlert = true
                        }) {
                            HStack {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                Text("立即刷新全部桌面小组件")
                                    .fontWeight(.semibold)
                            }
                        }
                        
                        Button(action: {
                            showHelpSheet = true
                        }) {
                            HStack {
                                Image(systemName: "questionmark.circle")
                                Text("小组件使用指南")
                                    .foregroundColor(settings.themeStyle.accentColor)
                            }
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                    
                    Section(header: Text("关于应用")) {
                        HStack {
                            Text("版本号")
                            Spacer()
                            Text("2.0.0 (Liquid Glass 极简纯净版)")
                                .foregroundColor(.white.opacity(0.65))
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("偏好设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                settings.syncFromSharedIfNewer()
            }
            .sensoryFeedback(.success, trigger: showReloadSuccessAlert)
            .alert("小组件同步指令已发出", isPresented: $showReloadSuccessAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text("已请求刷新桌面小组件。若使用全能签签名，也可直接在桌面【长按小组件 → 编辑小组件】填入相伴日期。")
            }
            .sheet(isPresented: $showHelpSheet) {
                WidgetTroubleshootingView()
            }
        }
        .preferredColorScheme(.dark)
    }
}

/// 小组件使用说明弹窗
struct WidgetTroubleshootingView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var settings = AppSettings.shared
    
    var body: some View {
        NavigationStack {
            ZStack {
                StarlightAmbientBackground(theme: settings.themeStyle)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        guideCard(
                            step: "1",
                            title: "桌面长按小组件 → 编辑小组件",
                            desc: "在桌面添加「人生倒计时」小组件后，长按并点【编辑小组件】，可自由切换视觉主题、展示焦点（双核/纯人生/纯相伴）、箴言开关，或直接填入相伴日期（如 2023-05-20）。"
                        )
                        
                        guideCard(
                            step: "2",
                            title: "四套光学玻璃主题联动",
                            desc: "支持星曜流光、黑曜液态、极光薄雾与琥珀暖阳四种风格，可在设置页全局切换，也可在桌面小组件中独立覆盖。"
                        )
                    }
                    .padding()
                }
            }
            .navigationTitle("使用技巧")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("好的") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func guideCard(step: String, title: String, desc: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle().fill(settings.themeStyle.accentColor.opacity(0.20)).frame(width: 28, height: 28)
                Text(step).font(.system(size: 13, weight: .bold)).foregroundColor(settings.themeStyle.accentColor)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                Text(desc).font(.system(size: 12)).foregroundColor(.white.opacity(0.70)).lineSpacing(3)
            }
        }
        .padding(14)
        .liquidGlassCard(cornerRadius: 16, tint: settings.themeStyle.glassTint)
    }
}
