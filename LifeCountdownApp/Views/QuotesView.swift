import SwiftUI

/// 哲学箴言与生命随想浏览页（Liquid Glass 液态玻璃版）
struct QuotesView: View {
    @ObservedObject var settings = AppSettings.shared
    let quotes = PhilosophyQuoteRepository.quotes
    
    private var theme: AppThemeStyle {
        settings.themeStyle
    }
    
    var body: some View {
        let todayQuoteContent = PhilosophyQuoteRepository.todayQuote().content
        
        NavigationStack {
            ZStack {
                StarlightAmbientBackground(theme: theme)
                
                ScrollView {
                    LazyVStack(spacing: 14) {
                        HStack {
                            Text("共 \(quotes.count) 句 · 每日自动轮换")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white.opacity(0.45))
                                .kerning(0.2)
                            Spacer()
                        }
                        .padding(.horizontal, 4)
                        .padding(.bottom, 2)
                        
                        ForEach(quotes) { item in
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 8) {
                                    Image(systemName: "quote.bubble.fill")
                                        .foregroundColor(theme.accentColor.opacity(0.9))
                                    Text(item.author)
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(.white)
                                    if item.content == todayQuoteContent {
                                        Text("今日")
                                            .font(.system(size: 10, weight: .semibold))
                                            .foregroundColor(theme.accentColor)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 2)
                                            .background(theme.accentColor.opacity(0.16), in: Capsule())
                                    }
                                    Spacer()
                                    if !item.source.isEmpty {
                                        Text(item.source)
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.55))
                                    }
                                }
                                
                                Text(item.content)
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.88))
                                    .lineSpacing(5)
                                    .kerning(0.2)
                            }
                            .padding(18)
                            .liquidGlassCard(cornerRadius: 18, tint: theme.glassTint)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("生命箴言")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
}
