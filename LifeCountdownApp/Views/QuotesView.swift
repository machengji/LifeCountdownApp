import SwiftUI

/// 哲学箴言与生命随想浏览页（Liquid Glass 液态玻璃版）
struct QuotesView: View {
    @ObservedObject var settings = AppSettings.shared
    let quotes = PhilosophyQuoteRepository.quotes
    
    private var theme: AppThemeStyle {
        settings.themeStyle
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                StarlightAmbientBackground(theme: theme)
                
                ScrollView {
                    VStack(spacing: 14) {
                        ForEach(quotes) { item in
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "quote.bubble.fill")
                                        .foregroundColor(theme.accentColor.opacity(0.9))
                                    Text(item.author)
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text(item.source)
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.55))
                                }
                                
                                Text(item.content)
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.88))
                                    .lineSpacing(5)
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
