import SwiftUI

/// 900格人生画布视图（Apple 按压即时反馈 + 同帧触觉 + 减弱动态无障碍适配）
struct LifeGridView: View {
    @ObservedObject var settings = AppSettings.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedMonthIndex: Int? = nil
    @State private var gridTapFeedback = 0
    @State private var pulseCurrentCell = false
    
    private var theme: AppThemeStyle {
        settings.themeStyle
    }
    
    private var snapshot: LifeProgressSnapshot {
        LifeCalculator.calculate(birthDate: settings.birthDate, targetAge: settings.targetAge)
    }
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 12)
    
    var body: some View {
        NavigationStack {
            ZStack {
                StarlightAmbientBackground(theme: theme)
                
                ScrollView {
                    VStack(spacing: 18) {
                        // 顶部统计卡片
                        statsHeaderCard
                        
                        // 图例指示条
                        legendBar
                        
                        // 核心网格矩阵（每个格子支持 Touch-Down 即时反馈 + 轻触觉）
                        LazyVGrid(columns: columns, spacing: 4) {
                            ForEach(0..<snapshot.totalMonths, id: \.self) { index in
                                Button {
                                    gridTapFeedback += 1
                                    selectedMonthIndex = index
                                } label: {
                                    monthCell(for: index)
                                }
                                .buttonStyle(ApplePressButtonStyle())
                            }
                        }
                        .padding(14)
                        .liquidGlassCard(cornerRadius: 20, tint: theme.glassTint)
                        .padding(.horizontal)
                        .sensoryFeedback(.impact(weight: .light), trigger: gridTapFeedback)
                        
                        Text("💡 每行代表一周岁（12个月），点击任意方格查看历法年月与人生阶段")
                            .font(.system(size: 12))
                            .kerning(0.2)
                            .foregroundColor(.white.opacity(0.64))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                            .padding(.bottom, 20)
                    }
                    .padding(.top, 10)
                }
            }
            .navigationTitle("人生小格画布")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                if !reduceMotion {
                    withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                        pulseCurrentCell = true
                    }
                }
            }
            .sheet(item: Binding<IdentifiableInt?>(
                get: { selectedMonthIndex.map { IdentifiableInt(value: $0) } },
                set: { selectedMonthIndex = $0?.value }
            )) { item in
                MonthDetailSheet(
                    monthIndex: item.value,
                    birthDate: settings.birthDate,
                    currentPassedMonths: snapshot.passedMonths
                )
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - 顶部统计卡片
    private var statsHeaderCard: some View {
        HStack(spacing: 16) {
            statItem(title: "已度过", count: snapshot.passedMonths, unit: "月", color: .white.opacity(0.78))
            Divider().background(Color.white.opacity(0.10)).frame(height: 36)
            statItem(title: "正在度过", count: 1, unit: "月", color: theme.accentColor)
            Divider().background(Color.white.opacity(0.10)).frame(height: 36)
            statItem(title: "余生尚存", count: snapshot.remainingMonths, unit: "月", color: Color(red: 0.35, green: 0.78, blue: 1.0))
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 20)
        .liquidGlassCard(cornerRadius: 18, tint: theme.glassTint)
        .padding(.horizontal)
    }
    
    private func statItem(title: String, count: Int, unit: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 12))
                .kerning(0.2)
                .foregroundColor(.white.opacity(0.64))
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text("\(count)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .kerning(-0.4)
                    .foregroundColor(color)
                Text(unit)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.58))
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - 图例
    private var legendBar: some View {
        HStack(spacing: 16) {
            legendItem(color: Color.white.opacity(0.32), text: "已成过往")
            legendItem(color: theme.accentColor, text: "此时此刻")
            legendItem(color: Color.white.opacity(0.09), text: "未来时光")
        }
        .font(.system(size: 11))
        .kerning(0.2)
        .foregroundColor(.white.opacity(0.72))
    }
    
    private func legendItem(color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 10, height: 10)
            Text(text)
        }
    }
    
    // MARK: - 单个月份格子
    @ViewBuilder
    private func monthCell(for index: Int) -> some View {
        let isPassed = index < snapshot.passedMonths
        let isCurrent = index == snapshot.passedMonths
        let activePulse = !reduceMotion && pulseCurrentCell
        
        ZStack {
            RoundedRectangle(cornerRadius: 3)
                .fill(cellColor(isPassed: isPassed, isCurrent: isCurrent))
                .aspectRatio(1.0, contentMode: .fit)
            
            if isCurrent {
                RoundedRectangle(cornerRadius: 3)
                    .stroke(theme.accentColor.opacity(reduceMotion ? 0.95 : (activePulse ? 1.0 : 0.45)), lineWidth: 1.6)
                    .shadow(color: theme.accentColor.opacity(reduceMotion ? 0.45 : (activePulse ? 0.85 : 0.25)), radius: reduceMotion ? 3 : (activePulse ? 5 : 2))
            }
        }
    }
    
    private func cellColor(isPassed: Bool, isCurrent: Bool) -> Color {
        if isCurrent {
            return theme.accentColor
        } else if isPassed {
            return Color.white.opacity(0.30)
        } else {
            return Color.white.opacity(0.08)
        }
    }
}

struct IdentifiableInt: Identifiable {
    let id = UUID()
    let value: Int
}
