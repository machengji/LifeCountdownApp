import SwiftUI

@main
struct LifeCountdownApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @ObservedObject var settings = AppSettings.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab = 0
    @State private var showOnboarding = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MainDashboardView()
                .tabItem {
                    Label("印迹", systemImage: "hourglass")
                }
                .tag(0)
            
            LifeGridView()
                .tabItem {
                    Label("九百格", systemImage: "square.grid.3x3.fill")
                }
                .tag(1)
            
            QuotesView()
                .tabItem {
                    Label("随想", systemImage: "quote.bubble")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape")
                }
                .tag(3)
        }
        .tint(settings.themeStyle.accentColor)
        .preferredColorScheme(.dark)
        .onAppear {
            if !settings.hasCompletedOnboarding {
                showOnboarding = true
            }
            settings.notifyWidgetReload()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                settings.syncFromSharedIfNewer()
                settings.notifyWidgetReload()
            } else if newPhase == .inactive || newPhase == .background {
                // 切回桌面瞬间立刻冲刷未落盘的防抖改动，防止小组件读到旧值
                settings.flushPendingPersistIfNeeded()
            }
        }
        .sheet(isPresented: $showOnboarding) {
            QuickOnboardingSheet()
        }
        .onOpenURL { url in
            guard url.scheme == "lifecountdown" else { return }
            switch url.host {
            case "home": selectedTab = 0
            case "grid": selectedTab = 1
            case "quotes": selectedTab = 2
            case "settings": selectedTab = 3
            default: selectedTab = 0
            }
        }
    }
}
