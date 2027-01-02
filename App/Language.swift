import SwiftUI

/// 语言管理：默认跟随系统，可在设置里手动选择，切换即时生效。
/// 机型介绍等数据内容保持中文原文，只翻译 UI 文案。
final class LanguageManager: ObservableObject {
    /// system / zh-Hans / en / zh-Hant / ja
    @AppStorage("languageMode") private var storedMode: String = "system"

    var mode: String {
        get { storedMode }
        set {
            objectWillChange.send()
            storedMode = newValue
        }
    }

    /// 实际生效的语言：手动选择直接用，跟随系统时按系统偏好语言映射
    var effectiveLanguage: String {
        if storedMode != "system" { return storedMode }
        return Self.systemLanguage()
    }

    static func systemLanguage() -> String {
        for preferred in Locale.preferredLanguages {
            let code = preferred.lowercased()
            if code.contains("zh-hant") || code.contains("zh-tw") || code.contains("zh-hk") || code.contains("zh-mo") {
                return "zh-Hant"
            }
            if code.hasPrefix("zh") { return "zh-Hans" }
            if code.hasPrefix("ja") { return "ja" }
            if code.hasPrefix("en") { return "en" }
        }
        return "en"
    }

    /// 语言的本地名称（用于设置里的选择器）
    func displayName(for code: String) -> String {
        switch code {
        case "zh-Hans": return "简体中文"
        case "zh-Hant": return "繁體中文"
        case "ja": return "日本語"
        default: return "English"
        }
    }

    /// 「跟随系统」选项的显示名，附带当前系统语言
    var followSystemLabel: String {
        "\(t("follow_system")) (\(displayName(for: Self.systemLanguage())))"
    }

    func t(_ key: String) -> String {
        guard let entry = Self.table[key] else { return key }
        return entry[effectiveLanguage] ?? entry["en"] ?? key
    }

    /// 带占位符的文案，占位符写作 {0} {1}
    func f(_ key: String, _ args: String...) -> String {
        var result = t(key)
        for (index, arg) in args.enumerated() {
            result = result.replacingOccurrences(of: "{\(index)}", with: arg)
        }
        return result
    }

    // key: [zh-Hans, en, zh-Hant, ja] 对应的字典
    private static let table: [String: [String: String]] = [
        "app_name": ["zh-Hans": "历代iPhone", "en": "iPhone History", "zh-Hant": "歷代iPhone", "ja": "歴代iPhone"],
        "home": ["zh-Hans": "主页", "en": "Home", "zh-Hant": "主頁", "ja": "ホーム"],
        "settings": ["zh-Hans": "设置", "en": "Settings", "zh-Hant": "設定", "ja": "設定"],
        "year_label": ["zh-Hans": "{0} 年", "en": "{0}", "zh-Hant": "{0} 年", "ja": "{0}年"],
        "models_count": ["zh-Hans": "{0} 款", "en": "{0} models", "zh-Hant": "{0} 款", "ja": "{0}モデル"],
        "no_models": ["zh-Hans": "没有找到机型", "en": "No models found", "zh-Hant": "沒有找到機型", "ja": "モデルが見つかりません"],
        "search_prompt": ["zh-Hans": "搜索机型 / 芯片 / 年份", "en": "Search models / chips / years", "zh-Hant": "搜尋機型 / 晶片 / 年份", "ja": "モデル / チップ / 年を検索"],
        "from_price": ["zh-Hans": "{0} 起", "en": "From {0}", "zh-Hant": "{0} 起", "ja": "{0}〜"],
        "appearance": ["zh-Hans": "外观", "en": "Appearance", "zh-Hant": "外觀", "ja": "外観"],
        "theme": ["zh-Hans": "主题", "en": "Theme", "zh-Hant": "主題", "ja": "テーマ"],
        "theme_system": ["zh-Hans": "跟随系统", "en": "System", "zh-Hant": "跟隨系統", "ja": "システム"],
        "theme_light": ["zh-Hans": "浅色", "en": "Light", "zh-Hant": "淺色", "ja": "ライト"],
        "theme_dark": ["zh-Hans": "深色", "en": "Dark", "zh-Hant": "深色", "ja": "ダーク"],
        "theme_hint": ["zh-Hans": "跟随系统时随手机深色/浅色模式自动切换", "en": "In System mode it follows your device's light/dark appearance", "zh-Hant": "跟隨系統時隨手機深色/淺色模式自動切換", "ja": "システム設定では端末のライト/ダークモードに自動で合わせます"],
        "language": ["zh-Hans": "语言", "en": "Language", "zh-Hant": "語言", "ja": "言語"],
        "follow_system": ["zh-Hans": "跟随系统", "en": "Follow System", "zh-Hant": "跟隨系統", "ja": "システムに従う"],
        "content_note": ["zh-Hans": "机型介绍内容为中文", "en": "Model descriptions are in Chinese", "zh-Hant": "機型介紹內容為中文", "ja": "モデルの紹介文は中国語です"],
        "favorites": ["zh-Hans": "收藏", "en": "Favorites", "zh-Hant": "收藏", "ja": "お気に入り"],
        "favorited_models": ["zh-Hans": "已收藏机型", "en": "Favorited models", "zh-Hant": "已收藏機型", "ja": "お気に入りのモデル"],
        "clear_favorites": ["zh-Hans": "清空收藏", "en": "Clear favorites", "zh-Hant": "清空收藏", "ja": "お気に入りをすべて削除"],
        "confirm_clear": ["zh-Hans": "清空全部收藏？", "en": "Clear all favorites?", "zh-Hant": "清空全部收藏？", "ja": "お気に入りをすべて削除しますか？"],
        "cancel": ["zh-Hans": "取消", "en": "Cancel", "zh-Hant": "取消", "ja": "キャンセル"],
        "data_update": ["zh-Hans": "数据更新", "en": "Data Updates", "zh-Hant": "資料更新", "ja": "データ更新"],
        "total_models": ["zh-Hans": "机型总数", "en": "Total models", "zh-Hant": "機型總數", "ja": "モデル総数"],
        "data_version": ["zh-Hans": "数据版本", "en": "Data version", "zh-Hant": "資料版本", "ja": "データバージョン"],
        "data_updated_at": ["zh-Hans": "数据更新于", "en": "Data updated", "zh-Hant": "資料更新於", "ja": "データ更新日"],
        "check_update": ["zh-Hans": "检查更新", "en": "Check for updates", "zh-Hant": "檢查更新", "ja": "更新を確認"],
        "checked_status": ["zh-Hans": "已检查，当前共 {0} 款（数据 v{1}）", "en": "Checked: {0} models (data v{1})", "zh-Hant": "已檢查，目前共 {0} 款（資料 v{1}）", "ja": "確認済み：全{0}モデル（データ v{1}）"],
        "data_hint": ["zh-Hans": "出新 iPhone 后更新仓库数据文件，App 拉取即自动新增，无需重装", "en": "When a new iPhone launches, the data file is updated and the app picks it up automatically — no reinstall needed", "zh-Hant": "出新 iPhone 後更新倉庫資料檔案，App 拉取即自動新增，無需重裝", "ja": "新しいiPhoneが出たらデータが更新され、アプリが自動で取り込みます。再インストールは不要です"],
        "storage": ["zh-Hans": "存储", "en": "Storage", "zh-Hant": "儲存", "ja": "ストレージ"],
        "clear_cache": ["zh-Hans": "清除图片缓存", "en": "Clear image cache", "zh-Hant": "清除圖片快取", "ja": "画像キャッシュを削除"],
        "cache_cleared": ["zh-Hans": "图片缓存已清除", "en": "Image cache cleared", "zh-Hant": "圖片快取已清除", "ja": "画像キャッシュを削除しました"],
        "author": ["zh-Hans": "作者", "en": "Author", "zh-Hant": "作者", "ja": "作者"],
        "about": ["zh-Hans": "关于", "en": "About", "zh-Hant": "關於", "ja": "このアプリについて"],
        "app_version": ["zh-Hans": "App 版本", "en": "App version", "zh-Hant": "App 版本", "ja": "アプリバージョン"],
        "source_label": ["zh-Hans": "机型与配图来源", "en": "Models & images source", "zh-Hant": "機型與配圖來源", "ja": "モデルと画像の出典"],
        "source_value": ["zh-Hans": "Apple 官方", "en": "Apple (official)", "zh-Hant": "Apple 官方", "ja": "Apple公式"],
        "github_repo": ["zh-Hans": "GitHub 仓库", "en": "GitHub repository", "zh-Hant": "GitHub 倉庫", "ja": "GitHubリポジトリ"],
        "tutorial": ["zh-Hans": "使用教程", "en": "Tutorial", "zh-Hant": "使用教學", "ja": "使い方"],
        "watch_tutorial": ["zh-Hans": "重新观看教程", "en": "Watch the tutorial again", "zh-Hant": "重新觀看教學", "ja": "チュートリアルをもう一度見る"],
        "skip": ["zh-Hans": "跳过", "en": "Skip", "zh-Hant": "跳過", "ja": "スキップ"],
        "next": ["zh-Hans": "下一步", "en": "Next", "zh-Hant": "下一步", "ja": "次へ"],
        "start": ["zh-Hans": "开始使用", "en": "Get Started", "zh-Hant": "開始使用", "ja": "はじめる"],
        "onb1_title": ["zh-Hans": "浏览历代机型", "en": "Browse every iPhone", "zh-Hant": "瀏覽歷代機型", "ja": "歴代モデルを眺める"],
        "onb1_body": ["zh-Hans": "从初代 iPhone 到最新款，按年份一路看下来。", "en": "From the original iPhone to the latest, organized by year.", "zh-Hant": "從初代 iPhone 到最新款，按年份一路看下來。", "ja": "初代iPhoneから最新モデルまで、年ごとに並んでいます。"],
        "onb2_title": ["zh-Hans": "搜索与筛选", "en": "Search & filter", "zh-Hant": "搜尋與篩選", "ja": "検索と絞り込み"],
        "onb2_body": ["zh-Hans": "顶部搜索机型、芯片或年份，点爱心只看收藏。", "en": "Search by model, chip or year at the top; tap the heart to see favorites only.", "zh-Hant": "頂部搜尋機型、晶片或年份，點愛心只看收藏。", "ja": "上部でモデル・チップ・年を検索。ハートでお気に入りだけ表示できます。"],
        "onb3_title": ["zh-Hans": "收藏喜欢的机型", "en": "Favorite the ones you love", "zh-Hant": "收藏喜歡的機型", "ja": "お気に入りに追加"],
        "onb3_body": ["zh-Hans": "在详情页点爱心收藏，设置里随时管理。", "en": "Tap the heart on a model's page to favorite it, and manage them in Settings.", "zh-Hant": "在詳情頁點愛心收藏，設定裡隨時管理。", "ja": "詳細ページのハートでお気に入り登録。設定でいつでも管理できます。"],
        "onb4_title": ["zh-Hans": "数据自动更新", "en": "Data updates itself", "zh-Hant": "資料自動更新", "ja": "データは自動更新"],
        "onb4_body": ["zh-Hans": "新机型发布后自动拉取，无需重装 App。", "en": "New models are fetched automatically when they launch — no reinstall needed.", "zh-Hant": "新機型發布後自動拉取，無需重裝 App。", "ja": "新モデルが出たら自動で取り込みます。再インストールは不要です。"],
        "spec_release": ["zh-Hans": "发布日期", "en": "Release date", "zh-Hant": "發布日期", "ja": "発売日"],
        "spec_chip": ["zh-Hans": "芯片", "en": "Chip", "zh-Hant": "晶片", "ja": "チップ"],
        "spec_screen": ["zh-Hans": "屏幕", "en": "Display", "zh-Hant": "螢幕", "ja": "ディスプレイ"],
        "spec_camera": ["zh-Hans": "摄像头", "en": "Camera", "zh-Hant": "相機", "ja": "カメラ"],
        "spec_storage": ["zh-Hans": "存储", "en": "Storage", "zh-Hant": "儲存", "ja": "ストレージ"],
        "spec_price": ["zh-Hans": "起售价", "en": "Starting price", "zh-Hant": "起售價", "ja": "発売価格"],
        "image_source": ["zh-Hans": "图片来源：{0}", "en": "Image source: {0}", "zh-Hant": "圖片來源：{0}", "ja": "画像出典：{0}"],
    ]
}
