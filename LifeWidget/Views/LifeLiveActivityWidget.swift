import SwiftUI
import WidgetKit
import ActivityKit

/// 灵动岛与锁屏实时活动组件 (ActivityKit + Dynamic Island)
struct LifeLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: LifeLiveActivityAttributes.self) { context in
            // MARK: - 锁屏 / 横幅实时活动视图
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.14), lineWidth: 5)
                    Circle()
                        .trim(from: 0, to: CGFloat(min(max(context.state.dayProgressRatio, 0), 1)))
                        .stroke(
                            AngularGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.72, blue: 0.22),
                                    Color(red: 1.0, green: 0.35, blue: 0.58),
                                    Color(red: 1.0, green: 0.72, blue: 0.22)
                                ],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                    
                    Image(systemName: "hourglass")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red: 1.0, green: 0.72, blue: 0.24))
                }
                .frame(width: 44, height: 44)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("余生 \(context.state.remainingLifeDays) 天")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text("(\(context.state.lifeProgressPercent))")
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundColor(Color(red: 1.0, green: 0.72, blue: 0.24))
                    }
                    
                    HStack(spacing: 10) {
                        Text("今日剩 \(context.state.dayRemainingHours)h \(context.state.dayRemainingMinutes)m")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white.opacity(0.78))
                        
                        if let together = context.state.togetherDays {
                            Label("相伴 \(together) 天", systemImage: "heart.fill")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundColor(Color(red: 1.0, green: 0.45, blue: 0.65))
                        }
                    }
                    
                    Text(context.state.quoteShort)
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.55))
                        .lineLimit(1)
                }
                
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .activityBackgroundTint(Color(red: 0.06, green: 0.07, blue: 0.13).opacity(0.88))
            .activitySystemActionForegroundColor(.white)
            
        } dynamicIsland: { context in
            DynamicIsland {
                // MARK: - 灵动岛展开态
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Label("余生倒计时", systemImage: "hourglass")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(Color(red: 1.0, green: 0.72, blue: 0.24))
                        Text("\(context.state.remainingLifeDays) 天")
                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                    }
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        if let together = context.state.togetherDays {
                            Label(context.state.partnerName, systemImage: "heart.fill")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(Color(red: 1.0, green: 0.45, blue: 0.65))
                            Text("\(together) 天")
                                .font(.system(size: 17, weight: .heavy, design: .rounded))
                                .foregroundColor(Color(red: 1.0, green: 0.55, blue: 0.72))
                        } else {
                            Text("今日剩余")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(.white.opacity(0.65))
                            Text("\(context.state.dayRemainingHours)h \(context.state.dayRemainingMinutes)m")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                    }
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.white.opacity(0.14))
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color(red: 1.0, green: 0.70, blue: 0.22),
                                                Color(red: 1.0, green: 0.35, blue: 0.58)
                                            ],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: max(6, min(geo.size.width, geo.size.width * CGFloat(context.state.dayProgressRatio))))
                            }
                        }
                        .frame(height: 5)
                        
                        HStack {
                            Text("今日已过 \(Int(context.state.dayProgressRatio * 100))% · 人生进度 \(context.state.lifeProgressPercent)")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                            Spacer()
                            Text("目标 \(context.attributes.targetAge) 岁")
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                }
            } compactLeading: {
                Image(systemName: "hourglass")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(red: 1.0, green: 0.72, blue: 0.24))
            } compactTrailing: {
                Text("\(context.state.remainingLifeDays)d")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            } minimal: {
                Image(systemName: "hourglass")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color(red: 1.0, green: 0.72, blue: 0.24))
            }
            .keylineTint(Color(red: 1.0, green: 0.68, blue: 0.22))
        }
    }
}
