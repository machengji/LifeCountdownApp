import SwiftUI

/// 多维度时间进度指标展示卡片（Apple 临界阻尼弹簧 + 等宽数字 + Vibrancy 清晰度）
struct TimeDimensionCard: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let title: String
    let icon: String
    let currentPassed: Int
    let total: Int
    let unit: String
    let ratio: Double
    let accentColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(title, systemImage: icon)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(accentColor)
                Spacer()
                Text(String(format: "%.1f%%", ratio * 100))
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundColor(.white)
            }
            
            // 线性进度条（临界阻尼弹簧，无冗余回弹）
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.10))
                        .frame(height: 7)
                    
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [accentColor.opacity(0.85), accentColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, min(geometry.size.width, geometry.size.width * CGFloat(ratio))), height: 7)
                        .animation(
                            reduceMotion ? .easeOut(duration: 0.15) : .spring(response: 0.4, dampingFraction: 1.0),
                            value: ratio
                        )
                }
            }
            .frame(height: 7)
            
            HStack {
                Text("已流逝 \(currentPassed) \(unit)")
                    .font(.system(size: 11))
                    .monospacedDigit()
                    .kerning(0.2)
                    .foregroundColor(.white.opacity(0.66))
                Spacer()
                Text("剩余 \(max(0, total - currentPassed)) \(unit)")
                    .font(.system(size: 11, weight: .medium))
                    .monospacedDigit()
                    .kerning(0.2)
                    .foregroundColor(.white.opacity(0.75))
            }
        }
        .padding(14)
        .liquidGlassCard(cornerRadius: 16, tint: accentColor.opacity(0.08))
    }
}
