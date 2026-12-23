import SwiftUI

/// 首页核心仪表盘视图（Liquid Glass 液态玻璃版 · 相伴C位 + 自定义多倒计时）
struct MainDashboardView: View {
    @ObservedObject var settings = AppSettings.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var currentTime = Date()
    @State private var editingEvent: CustomCountdownEvent? = nil
    @State private var showAddCountdownSheet = false
    
    let timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    private var theme: AppThemeStyle {
        settings.themeStyle
    }
    
    private var snapshot: LifeProgressSnapshot {
        LifeCalculator.calculate(
            birthDate: settings.birthDate,
            targetAge: settings.targetAge,
            isTogetherEnabled: settings.isTogetherEnabled,
            togetherDate: settings.togetherDate,
            partnerName: settings.partnerName,
            asOf: currentTime
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                StarlightAmbientBackground(theme: theme)
                
                ScrollView {
                    VStack(spacing: 20) {
                        // 问候区
                        greetingHeader
                        
                        // 1. 重点 C 位：相伴时光 Hero 卡片（开启相伴纪念日时置顶）
                        if let togetherDays = snapshot.togetherDays {
                            togetherHeroCard(days: togetherDays)
                        }
                        
                        // 2. 自定义其他倒计时专区（支持添加/编辑/删除/置顶同步到小组件）
                        customCountdownsSection
                        
                        // 3. 人生环形倒计时卡片
                        countdownHeroCard
                        
                        // 4. 多维度时间感知卡片组（今年、本月、今日）
                        dimensionSection
                        
                        // 5. 今日哲学寄语预览
                        todayQuotePreview
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("时间印迹")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        editingEvent = nil
                        showAddCountdownSheet = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 19))
                            .foregroundColor(theme.accentColor)
                    }
                    .accessibilityLabel("添加倒计时")
                }
            }
            .onReceive(timer) { newTime in
                guard scenePhase == .active else { return }
                currentTime = newTime
            }
            .sheet(isPresented: $showAddCountdownSheet) {
                CountdownEditorSheet(
                    existingEvent: editingEvent,
                    theme: theme,
                    onSave: { event in
                        settings.upsertCountdown(event)
                    },
                    onDelete: { id in
                        settings.deleteCountdown(id: id)
                    }
                )
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - 问候区
    private var greetingHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("你好，\(settings.userName)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .kerning(-0.4)
                    .foregroundColor(.white)
                Text(settings.customMotto)
                    .font(.system(size: 13))
                    .kerning(0.2)
                    .foregroundColor(.white.opacity(0.68))
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(.top, 4)
    }
    
    // MARK: - C 位核心卡片：在一起多久（相伴时光 Hero）
    private func togetherHeroCard(days: Int) -> some View {
        let pinkAccent = Color(red: 1.0, green: 0.48, blue: 0.68)
        let annivRatio = snapshot.anniversaryProgressRatio ?? 0.0
        
        return VStack(spacing: 16) {
            HStack(alignment: .center) {
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [Color.pink.opacity(0.42), theme.primaryGlow.opacity(0.22)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 36, height: 36)
                        Image(systemName: "heart.fill")
                            .font(.system(size: 16))
                            .foregroundColor(pinkAccent)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("和 \(snapshot.partnerName) 在一起已经")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white.opacity(0.92))
                        if let dateStr = snapshot.togetherDateFormatted {
                            Text("始于 \(dateStr)")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(.white.opacity(0.58))
                        }
                    }
                }
                Spacer()
                Text("第 \(snapshot.nextAnniversaryYear ?? 1) 年")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(pinkAccent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.pink.opacity(0.18)))
            }
            
            // 超大号主视觉数字
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text("\(days)")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .kerning(-1.5)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, pinkAccent],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .contentTransition(.numericText())
                    .shadow(color: pinkAccent.opacity(0.35), radius: 12)
                Text("天")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(pinkAccent)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 2)
            
            // 周年进度条
            VStack(spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.10))
                        Capsule()
                            .fill(LinearGradient(colors: [pinkAccent, theme.primaryGlow], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(8, geo.size.width * CGFloat(annivRatio)))
                    }
                }
                .frame(height: 6)
                
                HStack {
                    Text("距 \(snapshot.nextAnniversaryYear ?? 1) 周年剩 \(snapshot.daysUntilNextAnniversary ?? 0) 天")
                        .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(pinkAccent)
                    Spacer()
                    Text("余生同行约 \(snapshot.togetherRemainingDays ?? snapshot.remainingLifeDays) 天")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(.white.opacity(0.68))
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .liquidGlassCard(cornerRadius: 24, tint: Color.pink.opacity(0.16))
    }
    
    // MARK: - 自定义其他倒计时专区
    private var customCountdownsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("重要倒计时")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.92))
                Spacer()
                Button(action: {
                    editingEvent = nil
                    showAddCountdownSheet = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .bold))
                        Text("添加倒计时")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(theme.accentColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(theme.accentColor.opacity(0.15)))
                }
            }
            .padding(.horizontal, 4)
            
            if settings.customCountdowns.isEmpty {
                Button(action: {
                    editingEvent = nil
                    showAddCountdownSheet = true
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 20))
                            .foregroundColor(theme.accentColor)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("添加生日、旅行、考试或纪念日")
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(.white.opacity(0.88))
                            Text("支持置顶到桌面小组件实时同步")
                                .font(.system(size: 11.5))
                                .foregroundColor(.white.opacity(0.55))
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(14)
                    .liquidGlassCard(cornerRadius: 18, tint: theme.glassTint)
                }
                .buttonStyle(.plain)
            } else {
                VStack(spacing: 10) {
                    ForEach(settings.customCountdowns) { event in
                        countdownRow(event)
                            .onTapGesture {
                                editingEvent = event
                                showAddCountdownSheet = true
                            }
                            .contextMenu {
                                Button(action: { settings.togglePinCountdown(id: event.id) }) {
                                    Label(event.isPinned ? "取消小组件置顶" : "置顶到小组件", systemImage: event.isPinned ? "pin.slash" : "pin.fill")
                                }
                                Button(action: {
                                    editingEvent = event
                                    showAddCountdownSheet = true
                                }) {
                                    Label("编辑", systemImage: "pencil")
                                }
                                Button(role: .destructive, action: {
                                    settings.deleteCountdown(id: event.id)
                                }) {
                                    Label("删除", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
    }
    
    private func countdownRow(_ event: CustomCountdownEvent) -> some View {
        let color = countdownColor(for: event.colorKey)
        let delta = event.dayDelta(asOf: currentTime)
        
        return HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(color.opacity(0.20))
                    .frame(width: 40, height: 40)
                Image(systemName: event.icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(event.title)
                        .font(.system(size: 14.5, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    if event.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 9.5))
                            .foregroundColor(color)
                    }
                }
                Text(event.formattedDate)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.white.opacity(0.55))
            }
            
            Spacer()
            
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                if delta == 0 {
                    Text("就在今天")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(color)
                } else {
                    Text(event.statusPrefix(asOf: currentTime))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.62))
                    Text("\(event.absoluteDays(asOf: currentTime))")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(color)
                    Text("天")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(color.opacity(0.85))
                }
            }
        }
        .padding(14)
        .liquidGlassCard(cornerRadius: 18, tint: color.opacity(0.10))
    }
    
    private func countdownColor(for key: String) -> Color {
        switch key {
        case "pink": return Color(red: 1.0, green: 0.48, blue: 0.68)
        case "amber": return Color(red: 1.0, green: 0.72, blue: 0.30)
        case "violet": return Color(red: 0.68, green: 0.52, blue: 1.0)
        case "emerald": return Color(red: 0.28, green: 0.90, blue: 0.72)
        default: return Color(red: 0.35, green: 0.80, blue: 1.0)
        }
    }
    
    // MARK: - 人生倒计时卡片
    private var countdownHeroCard: some View {
        VStack(spacing: 16) {
            CircularProgressView(
                progress: snapshot.lifeProgressRatio,
                lineWidth: 16,
                primaryColor: theme.secondaryGlow,
                secondaryColor: theme.primaryGlow,
                title: "人生已度过",
                subtitle: "目标设为 \(snapshot.targetAge) 岁"
            )
            .frame(width: 186, height: 186)
            .padding(.top, 6)
            
            HStack(spacing: 12) {
                VStack(spacing: 3) {
                    Text("已走过时光")
                        .font(.system(size: 11))
                        .kerning(0.2)
                        .foregroundColor(.white.opacity(0.65))
                    Text("\(snapshot.passedLifeDays)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .kerning(-0.4)
                        .foregroundColor(.white)
                        .contentTransition(.numericText())
                    Text("天")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.58))
                }
                .frame(maxWidth: .infinity)
                
                Divider().background(Color.white.opacity(0.10)).frame(height: 34)
                
                VStack(spacing: 3) {
                    Text("预计尚剩余")
                        .font(.system(size: 11))
                        .kerning(0.2)
                        .foregroundColor(.white.opacity(0.65))
                    Text("\(snapshot.remainingLifeDays)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .kerning(-0.4)
                        .foregroundColor(theme.accentColor)
                        .contentTransition(.numericText())
                    Text("天")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.58))
                }
                .frame(maxWidth: .infinity)
                
                Divider().background(Color.white.opacity(0.10)).frame(height: 34)
                
                VStack(spacing: 3) {
                    Text("总规划时间")
                        .font(.system(size: 11))
                        .kerning(0.2)
                        .foregroundColor(.white.opacity(0.65))
                    Text("\(snapshot.totalLifeDays)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .kerning(-0.4)
                        .foregroundColor(.white.opacity(0.78))
                    Text("天")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.58))
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal)
            .padding(.bottom, 4)
        }
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .liquidGlassCard(cornerRadius: 24, tint: theme.glassTint)
    }
    
    // MARK: - 多维度时间感知
    private var dimensionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("多维度时间流逝")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.92))
                .padding(.leading, 4)
            
            VStack(spacing: 10) {
                TimeDimensionCard(
                    title: "\(snapshot.currentYear) 年度进程",
                    icon: "calendar",
                    currentPassed: snapshot.yearPassedDays,
                    total: snapshot.yearTotalDays,
                    unit: "天",
                    ratio: snapshot.yearProgressRatio,
                    accentColor: Color(red: 0.35, green: 0.78, blue: 1.0)
                )
                
                TimeDimensionCard(
                    title: "\(snapshot.currentMonth) 月度进程",
                    icon: "calendar.badge.clock",
                    currentPassed: snapshot.monthPassedDays,
                    total: snapshot.monthTotalDays,
                    unit: "天",
                    ratio: snapshot.monthProgressRatio,
                    accentColor: Color(red: 0.28, green: 0.90, blue: 0.75)
                )
                
                TimeDimensionCard(
                    title: "今日流逝进程",
                    icon: "sun.max",
                    currentPassed: 24 - snapshot.dayRemainingHours,
                    total: 24,
                    unit: "小时",
                    ratio: snapshot.dayProgressRatio,
                    accentColor: theme.accentColor
                )
            }
        }
    }
    
    // MARK: - 今日哲学寄语
    private var todayQuotePreview: some View {
        let quote = PhilosophyQuoteRepository.todayQuote(for: currentTime)
        
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "quote.opening")
                    .foregroundColor(theme.accentColor)
                Text("今日生命随想")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(theme.accentColor)
                Spacer()
            }
            
            Text(quote.content)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(.white.opacity(0.90))
                .lineSpacing(4)
            
            HStack {
                Spacer()
                Text("— \(quote.author) \(quote.source)")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.55))
            }
        }
        .padding(16)
        .liquidGlassCard(cornerRadius: 18, tint: theme.glassTint)
    }
}

/// 添加 / 编辑自定义倒计时弹窗
struct CountdownEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    let existingEvent: CustomCountdownEvent?
    let theme: AppThemeStyle
    let onSave: (CustomCountdownEvent) -> Void
    let onDelete: (UUID) -> Void
    
    @State private var title: String
    @State private var targetDate: Date
    @State private var icon: String
    @State private var colorKey: String
    @State private var isPinned: Bool
    
    private let iconOptions = ["star.fill", "heart.fill", "airplane", "birthday.cake.fill", "graduationcap.fill", "flame.fill", "gift.fill", "calendar"]
    private let colorOptions: [(key: String, label: String, color: Color)] = [
        ("pink", "玫瑰", Color(red: 1.0, green: 0.48, blue: 0.68)),
        ("cyan", "星海", Color(red: 0.35, green: 0.80, blue: 1.0)),
        ("amber", "琥珀", Color(red: 1.0, green: 0.72, blue: 0.30)),
        ("violet", "星云", Color(red: 0.68, green: 0.52, blue: 1.0)),
        ("emerald", "极光", Color(red: 0.28, green: 0.90, blue: 0.72))
    ]
    
    init(
        existingEvent: CustomCountdownEvent?,
        theme: AppThemeStyle,
        onSave: @escaping (CustomCountdownEvent) -> Void,
        onDelete: @escaping (UUID) -> Void
    ) {
        self.existingEvent = existingEvent
        self.theme = theme
        self.onSave = onSave
        self.onDelete = onDelete
        _title = State(initialValue: existingEvent?.title ?? "")
        _targetDate = State(initialValue: existingEvent?.targetDate ?? Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date())
        _icon = State(initialValue: existingEvent?.icon ?? "star.fill")
        _colorKey = State(initialValue: existingEvent?.colorKey ?? "cyan")
        _isPinned = State(initialValue: existingEvent?.isPinned ?? true)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("倒计时名称与日期") {
                    TextField("例如：日本旅行、生日、考研", text: $title)
                    DatePicker("目标日期", selection: $targetDate, displayedComponents: [.date])
                    Toggle("置顶并同步至桌面小组件", isOn: $isPinned)
                }
                
                Section("图标") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                        ForEach(iconOptions, id: \.self) { symbol in
                            Button(action: { icon = symbol }) {
                                Image(systemName: symbol)
                                    .font(.system(size: 18))
                                    .foregroundColor(icon == symbol ? .white : .white.opacity(0.55))
                                    .frame(width: 44, height: 38)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(icon == symbol ? theme.accentColor.opacity(0.35) : Color.white.opacity(0.06))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Section("主题色") {
                    HStack(spacing: 14) {
                        ForEach(colorOptions, id: \.key) { item in
                            Button(action: { colorKey = item.key }) {
                                VStack(spacing: 4) {
                                    Circle()
                                        .fill(item.color)
                                        .frame(width: 26, height: 26)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white, lineWidth: colorKey == item.key ? 2.5 : 0)
                                        )
                                    Text(item.label)
                                        .font(.system(size: 10))
                                        .foregroundColor(.white.opacity(0.75))
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                if let existing = existingEvent {
                    Section {
                        Button(role: .destructive, action: {
                            onDelete(existing.id)
                            dismiss()
                        }) {
                            HStack {
                                Spacer()
                                Text("删除此倒计时")
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle(existingEvent == nil ? "添加倒计时" : "编辑倒计时")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        var event = existingEvent ?? CustomCountdownEvent(title: trimmed, targetDate: targetDate)
                        event.title = trimmed
                        event.targetDate = targetDate
                        event.icon = icon
                        event.colorKey = colorKey
                        event.isPinned = isPinned
                        onSave(event)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
