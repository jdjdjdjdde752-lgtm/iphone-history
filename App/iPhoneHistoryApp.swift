import SwiftUI

/// 主题三档：跟随系统（默认）/ 浅色（白）/ 深色（黑），@AppStorage 持久化
enum ThemeMode: String, CaseIterable {
    case system, light, dark
    /// 文案 key，显示时经 LanguageManager 翻译
    var labelKey: String {
        switch self {
        case .system: return "theme_system"
        case .light: return "theme_light"
        case .dark: return "theme_dark"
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
    @StateObject private var lang = LanguageManager()
    @AppStorage("themeMode") private var themeMode: ThemeMode = .system
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(lang)
                .environment(\.locale, Locale(identifier: lang.effectiveLanguage))
                .preferredColorScheme(themeMode.colorScheme)
                .task { await store.refreshRemote() }
        }
    }
}
