import SwiftUI

/// 首页核心仪表盘视图（Liquid Glass 液态玻璃版）
struct MainDashboardView: View {
    @ObservedObject var settings = AppSettings.shared
    @ObservedObject var liveActivity = LiveActivityManager.shared
    @State private var currentTime = Date()
    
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
                    VStack(spacing: 18) {
                        // 问候区 + 灵动岛快捷控制胶囊
                        greetingHeader
                        
                        // 核心环形倒计时 Hero 卡片
                        countdownHeroCard
                        
                        // 相伴时光纪念日专属卡片
                        if let togetherDays = snapshot.togetherDays {
                            togetherCard(days: togetherDays)
                        }
                        
                        // 多维度时间感知卡片组（一生、今年、本月、今日）
                        dimensionSection
                        
                        // 今日哲学寄语预览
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
            .onAppear {
                liveActivity.refreshRunningState()
            }
            .onReceive(timer) { newTime in
                currentTime = newTime
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - 问候区与灵动岛胶囊
    private var greetingHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("你好，\(settings.userName)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(settings.customMotto)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.68))
                    .lineLimit(2)
            }
            
            Spacer()
            
            LiquidGlassGroup(spacing: 8) {
                Button {
                    let quote = PhilosophyQuoteRepository.todayQuote(for: currentTime)
                    if liveActivity.isRunning {
                        liveActivity.endAll()
                    } else {
                        liveActivity.startOrUpdate(snapshot: snapshot, quote: quote, userName: settings.userName)
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: liveActivity.isRunning ? "waveform.path.ecg" : "sparkles")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(liveActivity.isRunning ? .green : theme.accentColor)
                        Text(liveActivity.isRunning ? "灵动岛运行中" : "开启灵动岛")
                            .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .liquidGlassCapsule(
                        tint: liveActivity.isRunning ? .green.opacity(0.22) : theme.glassTint,
                        interactive: true
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 4)
    }
    
    // MARK: - 核心倒计时卡片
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
            .frame(width: 200, height: 200)
            .padding(.top, 6)
            
            HStack(spacing: 12) {
                VStack(spacing: 3) {
                    Text("已走过时光")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.62))
                    Text("\(snapshot.passedLifeDays)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .contentTransition(.numericText())
                    Text("天")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.55))
                }
                .frame(maxWidth: .infinity)
                
                Divider().background(Color.white.opacity(0.15)).frame(height: 34)
                
                VStack(spacing: 3) {
                    Text("预计尚剩余")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.62))
                    Text("\(snapshot.remainingLifeDays)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(theme.accentColor)
                        .contentTransition(.numericText())
                    Text("天")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.55))
                }
                .frame(maxWidth: .infinity)
                
                Divider().background(Color.white.opacity(0.15)).frame(height: 34)
                
                VStack(spacing: 3) {
                    Text("总规划时间")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.62))
                    Text("\(snapshot.totalLifeDays)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.75))
                    Text("天")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.55))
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
    
    // MARK: - 相伴时光与陪伴倒计时卡片
    private func togetherCard(days: Int) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [Color.pink.opacity(0.32), theme.primaryGlow.opacity(0.18)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 48, height: 48)
                    Image(systemName: "heart.fill")
                        .font(.system(size: 22))
                        .foregroundColor(Color(red: 1.0, green: 0.42, blue: 0.62))
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text("和 \(snapshot.partnerName) 已经在一起")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white.opacity(0.72))
                        Spacer()
                        if let dateStr = snapshot.togetherDateFormatted {
                            Text("始于 \(dateStr)")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(.white.opacity(0.55))
                        }
                    }
                    
                    HStack(alignment: .lastTextBaseline, spacing: 3) {
                        Text("\(days)")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(red: 1.0, green: 0.48, blue: 0.66))
                            .contentTransition(.numericText())
                        Text("天")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color(red: 1.0, green: 0.48, blue: 0.66).opacity(0.85))
                    }
                }
            }
            
            Divider().background(Color.white.opacity(0.14))
            
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("距 \(snapshot.nextAnniversaryYear ?? 1) 周年纪念倒计时")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.60))
                    Text("剩 \(snapshot.daysUntilNextAnniversary ?? 0) 天")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 1.0, green: 0.48, blue: 0.66))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Divider().background(Color.white.opacity(0.14)).frame(height: 28)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("余生陪伴倒计时")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.60))
                    Text("\(snapshot.togetherRemainingDays ?? snapshot.remainingLifeDays) 天")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(theme.accentColor)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(16)
        .liquidGlassCard(cornerRadius: 20, tint: Color.pink.opacity(0.12))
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
