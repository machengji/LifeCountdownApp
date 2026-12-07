import SwiftUI

/// 个人设置、液态玻璃主题、灵动岛与小组件同步偏好页面（极简优先排序版）
struct SettingsView: View {
    @ObservedObject var settings = AppSettings.shared
    @ObservedObject var liveActivity = LiveActivityManager.shared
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
                    Section(header: Text("相伴时光"), footer: Text("修改后会自动同步至主屏与小组件；侧载安装也可直接长按桌面可配版小组件点「编辑」填入日期。")) {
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
                        footer: Text("主 App 与「可配置液态玻璃小组件（跟随主 App）」同步生效。")
                    ) {
                        Picker("主题风格", selection: $settings.themeStyleRaw) {
                            ForEach(AppThemeStyle.allCases) { style in
                                Text("\(style.displayName) · \(style.subtitle)")
                                    .tag(style.rawValue)
                            }
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                    
                    // 4. 灵动岛实时活动
                    Section(
                        header: Text("灵动岛与锁屏实时活动"),
                        footer: Text(liveActivity.lastStatusMessage ?? "开启后可在灵动岛与锁屏横幅实时查看余生天数与今日剩余时长。")
                    ) {
                        Button {
                            let now = Date()
                            let snapshot = LifeCalculator.calculate(
                                birthDate: settings.birthDate,
                                targetAge: settings.targetAge,
                                isTogetherEnabled: settings.isTogetherEnabled,
                                togetherDate: settings.togetherDate,
                                partnerName: settings.partnerName,
                                asOf: now
                            )
                            let quote = PhilosophyQuoteRepository.todayQuote(for: now)
                            liveActivity.startOrUpdate(snapshot: snapshot, quote: quote, userName: settings.userName)
                        } label: {
                            HStack {
                                Image(systemName: "sparkles")
                                    .foregroundColor(settings.themeStyle.accentColor)
                                Text(liveActivity.isRunning ? "同步最新进度到灵动岛" : "开启灵动岛实时活动")
                                    .fontWeight(.semibold)
                            }
                        }
                        
                        if liveActivity.isRunning {
                            Button(role: .destructive) {
                                liveActivity.endAll()
                            } label: {
                                HStack {
                                    Image(systemName: "xmark.circle")
                                    Text("关闭灵动岛实时活动")
                                }
                            }
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                    
                    // 5. 个性化表达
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
                    
                    // 6. 小组件同步与使用指南（低频收拢）
                    Section(header: Text("小组件同步与帮助")) {
                        Button(action: {
                            settings.persistAll()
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
                                Text("小组件与 Siri 语音使用指南")
                                    .foregroundColor(settings.themeStyle.accentColor)
                            }
                        }
                    }
                    .listRowBackground(Color.white.opacity(0.08))
                    
                    Section(header: Text("关于应用")) {
                        HStack {
                            Text("版本号")
                            Spacer()
                            Text("2.0.0 (Liquid Glass 极简版)")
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
                settings.persistAll()
                liveActivity.refreshRunningState()
            }
            .alert("小组件同步指令已发出", isPresented: $showReloadSuccessAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text("已请求刷新桌面小组件。若使用全能签签名，也可直接在桌面【长按可配版小组件 → 编辑小组件】填入相伴日期。")
            }
            .sheet(isPresented: $showHelpSheet) {
                WidgetTroubleshootingView()
            }
        }
        .preferredColorScheme(.dark)
    }
}

/// 小组件与 Siri 使用说明弹窗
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
                            title: "桌面长按可配版小组件 → 编辑小组件",
                            desc: "添加「人生倒计时 · 液态玻璃可配版」后，长按并点【编辑小组件】，可自由切换主题、展示焦点（双核/纯人生/纯相伴）、箴言开关，或直接填入相伴日期（如 2023-05-20）。"
                        )
                        
                        guideCard(
                            step: "2",
                            title: "一键开启灵动岛实时活动",
                            desc: "在首页右上角或设置页点击「开启灵动岛实时活动」，即可在灵动岛和锁屏横幅实时查看余生天数、今日剩余时长与相伴天数。"
                        )
                        
                        guideCard(
                            step: "3",
                            title: "Siri 语音直达查询",
                            desc: "直接对 Siri 说「在人生倒计时查询人生进度」或「在人生倒计时查询相伴时光」，无需打开 App 即可语音播报。"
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
