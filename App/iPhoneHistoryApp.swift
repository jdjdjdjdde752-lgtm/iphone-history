import SwiftUI

/// 主题三档：跟随系统（默认）/ 浅色（白）/ 深色（黑），@AppStorage 持久化
enum ThemeMode: String, CaseIterable {
    case system, light, dark
    var label: String {
        switch self {
        case .system: return "跟随系统"
        case .light: return "浅色"
        case .dark: return "深色"
        }
    }
    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.fill"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

@main struct iPhoneHistoryApp: App {
    @StateObject private var store = Store()
    @AppStorage("themeMode") private var themeMode: ThemeMode = .system
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(themeMode.colorScheme)
                .task { await store.refreshRemote() }
        }
    }
}
