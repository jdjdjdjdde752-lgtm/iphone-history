import SwiftUI
struct ContentView: View {
    @EnvironmentObject var lang: LanguageManager
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    var body: some View {
        Group {
            if hasSeenOnboarding {
                TabView {
                    HomeView()
                        .tabItem { Label(lang.t("home"), systemImage: "house.fill") }
                    SettingsView()
                        .tabItem { Label(lang.t("settings"), systemImage: "gearshape.fill") }
                }
                .tint(.primary)
            } else {
                OnboardingView {
                    withAnimation(.easeInOut(duration: 0.35)) { hasSeenOnboarding = true }
                }
            }
        }
    }
}
/// 首次进入的使用教程：全屏分页滑动，设置里可重看
struct OnboardingView: View {
    @EnvironmentObject var lang: LanguageManager
    let onFinish: () -> Void
    @State private var page = 0
    private let pages: [(icon: String, titleKey: String, bodyKey: String)] = [
        ("iphone", "onb1_title", "onb1_body"),
        ("magnifyingglass", "onb2_title", "onb2_body"),
        ("heart.fill", "onb3_title", "onb3_body"),
        ("arrow.triangle.2.circlepath", "onb4_title", "onb4_body"),
    ]
    var body: some View {
        ZStack {
            AppBackground()
            TabView(selection: $page) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                    VStack(spacing: 24) {
                        Image(systemName: item.icon)
                            .font(.system(size: 56, weight: .light))
                            .frame(width: 132, height: 132)
                            .glassEffect(.regular, in: .circle)
                        Text(lang.t(item.titleKey))
                            .font(.title.bold())
                            .multilineTextAlignment(.center)
                        Text(lang.t(item.bodyKey))
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                    }
                    .padding(.horizontal, 36)
                    .padding(.bottom, 110)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            VStack {
                Spacer()
                HStack {
                    Button(lang.t("skip")) { onFinish() }
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .glassEffect(.regular.interactive(), in: .capsule)
                    Spacer()
                    if page < pages.count - 1 {
                        Button(lang.t("next")) {
                            withAnimation(.easeInOut(duration: 0.3)) { page += 1 }
                        }
                        .font(.body.weight(.semibold))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .glassEffect(.regular.interactive(), in: .capsule)
                    } else {
                        Button(lang.t("start")) { onFinish() }
                            .font(.body.weight(.semibold))
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .glassEffect(.regular.interactive(), in: .capsule)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
        }
    }
}
struct HomeView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var lang: LanguageManager
    @State private var query = ""
    @State private var showFavoritesOnly = false
    var filtered: [IPhoneModel] {
        store.models.filter { m in
            (!showFavoritesOnly || store.favorites.contains(m.id)) &&
            (query.isEmpty || m.name.localizedCaseInsensitiveContains(query) || m.chip.localizedCaseInsensitiveContains(query) || String(m.year).contains(query))
        }
    }
    var years: [Int] { Array(Set(filtered.map(\.year))).sorted(by: >) }
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    GlassEffectContainer(spacing: 16) {
                        LazyVStack(spacing: 16) {
                            ForEach(years, id: \.self) { year in
                                Section {
                                    ForEach(filtered.filter { $0.year == year }) { model in
                                        NavigationLink(value: model) { ModelCard(model: model) }
                                            .buttonStyle(.plain)
                                    }
                                } header: {
                                    HStack {
                                        Text(lang.f("year_label", String(year))).font(.title3.bold())
                                        Spacer()
                                        Text(lang.f("models_count", String(filtered.filter { $0.year == year }.count))).font(.caption).foregroundStyle(.secondary)
                                    }.padding(.horizontal, 4)
                                }
                            }
                            if filtered.isEmpty {
                                Text(lang.t("no_models")).foregroundStyle(.secondary).padding(.top, 60)
                            }
                        }.padding()
                    }
                }
            }
            .navigationTitle(lang.t("app_name"))
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: Text(lang.t("search_prompt")))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showFavoritesOnly.toggle() } label: {
                        Image(systemName: showFavoritesOnly ? "heart.fill" : "heart")
                    }.glassEffect(.regular.interactive(), in: .circle)
                }
            }
            .navigationDestination(for: IPhoneModel.self) { DetailView(model: $0) }
        }
    }
}
struct SettingsView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var lang: LanguageManager
    @AppStorage("themeMode") private var themeMode: ThemeMode = .system
    @State private var checking = false
    /// 0 无提示 / 1 已检查更新 / 2 图片缓存已清除（渲染时按当前语言显示）
    @State private var statusKind = 0
    @State private var confirmClear = false
    @State private var showTutorial = false
    var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    GlassEffectContainer(spacing: 16) {
                        VStack(spacing: 16) {
                            card(lang.t("language")) {
                                Picker(lang.t("language"), selection: Binding(
                                    get: { lang.mode },
                                    set: { lang.mode = $0 }
                                )) {
                                    Text(lang.followSystemLabel).tag("system")
                                    Text("简体中文").tag("zh-Hans")
                                    Text("English").tag("en")
                                    Text("繁體中文").tag("zh-Hant")
                                    Text("日本語").tag("ja")
                                }.pickerStyle(.menu)
                                Text(lang.t("content_note")).font(.caption).foregroundStyle(.secondary)
                            }
                            card(lang.t("appearance")) {
                                Picker(lang.t("theme"), selection: $themeMode) {
                                    ForEach(ThemeMode.allCases, id: \.self) { mode in
                                        Label(lang.t(mode.labelKey), systemImage: mode.icon).tag(mode)
                                    }
                                }.pickerStyle(.segmented)
                                Text(lang.t("theme_hint")).font(.caption).foregroundStyle(.secondary)
                            }
                            card(lang.t("tutorial")) {
                                Button { showTutorial = true } label: {
                                    Label(lang.t("watch_tutorial"), systemImage: "play.rectangle")
                                }
                            }
                            card(lang.t("favorites")) {
                                row(lang.t("favorited_models"), lang.f("models_count", String(store.favorites.count)))
                                Button(role: .destructive) { confirmClear = true } label: {
                                    Label(lang.t("clear_favorites"), systemImage: "trash")
                                }.disabled(store.favorites.isEmpty)
                            }
                            card(lang.t("data_update")) {
                                row(lang.t("total_models"), lang.f("models_count", String(store.models.count)))
                                row(lang.t("data_version"), "v\(store.dataVersion)")
                                if !store.dataUpdatedAt.isEmpty { row(lang.t("data_updated_at"), store.dataUpdatedAt) }
                                Button {
                                    checking = true; statusKind = 0
                                    Task {
                                        await store.refreshRemote()
                                        checking = false
                                        statusKind = 1
                                    }
                                } label: {
                                    if checking { ProgressView() } else { Label(lang.t("check_update"), systemImage: "arrow.triangle.2.circlepath") }
                                }.disabled(checking)
                                if statusKind == 1 {
                                    Text(lang.f("checked_status", String(store.models.count), String(store.dataVersion)))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Text(lang.t("data_hint")).font(.caption).foregroundStyle(.secondary)
                            }
                            card(lang.t("storage")) {
                                Button {
                                    URLCache.shared.removeAllCachedResponses()
                                    statusKind = 2
                                } label: { Label(lang.t("clear_cache"), systemImage: "photo.badge.arrow.down") }
                                if statusKind == 2 {
                                    Text(lang.t("cache_cleared")).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            card(lang.t("author")) {
                                Link(destination: URL(string: "https://github.com/jdjdjdjdde752-lgtm")!) {
                                    HStack(spacing: 14) {
                                        Image("AuthorAvatar")
                                            .resizable().scaledToFill()
                                            .frame(width: 56, height: 56)
                                            .clipShape(Circle())
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("小杜").font(.title3.weight(.semibold)).foregroundStyle(.blue)
                                            Text("github.com/jdjdjdjdde752-lgtm").font(.subheadline).foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                    }
                                }
                            }
                            card(lang.t("about")) {
                                row(lang.t("app_version"), appVersion)
                                row(lang.t("source_label"), lang.t("source_value"))
                                Link(destination: URL(string: "https://github.com/\(AppConfig.repoOwner)/\(AppConfig.repoName)")!) {
                                    Label(lang.t("github_repo"), systemImage: "chevron.left.forwardslash.chevron.right")
                                }
                            }
                        }.padding()
                    }
                }
            }
            .navigationTitle(lang.t("settings"))
            .confirmationDialog(lang.t("confirm_clear"), isPresented: $confirmClear, titleVisibility: .visible) {
                Button(lang.t("clear_favorites"), role: .destructive) { store.clearFavorites() }
                Button(lang.t("cancel"), role: .cancel) {}
            }
            .sheet(isPresented: $showTutorial) {
                OnboardingView { showTutorial = false }
                    .environmentObject(lang)
            }
        }
    }
    func card<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.headline)
            content()
        }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
            .glassEffect(.regular, in: .rect(cornerRadius: 24))
    }
    func row(_ k: String, _ v: String) -> some View {
        HStack { Text(k).foregroundStyle(.secondary); Spacer(); Text(v) }
    }
}
/// 系统语义背景：随深色/浅色模式自动黑白切换
struct AppBackground: View {
    var body: some View {
        Color(.systemBackground).ignoresSafeArea()
    }
}
struct ModelCard: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var lang: LanguageManager
    let model: IPhoneModel
    var body: some View {
        HStack(spacing: 14) {
            AsyncImage(url: URL(string: model.imageURL)) { phase in
                if let image = phase.image { image.resizable().scaledToFill() }
                else { ZStack { Color.secondary.opacity(0.15); Image(systemName: "iphone").foregroundStyle(.secondary) } }
            }.frame(width: 76, height: 76).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 18))
            VStack(alignment: .leading, spacing: 4) {
                Text(model.name).font(.headline)
                Text("\(model.releaseDate) · \(model.chip)").font(.subheadline).foregroundStyle(.secondary)
                Text("\(model.screen) · \(lang.f("from_price", model.price))").font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            if store.favorites.contains(model.id) { Image(systemName: "heart.fill").foregroundStyle(.pink) }
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
        }
        .padding(14)
        .glassEffect(.regular, in: .rect(cornerRadius: 24))
    }
}
struct DetailView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var lang: LanguageManager
    let model: IPhoneModel
    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                GlassEffectContainer(spacing: 16) {
                    VStack(spacing: 16) {
                        AsyncImage(url: URL(string: model.imageURL)) { phase in
                            if let image = phase.image { image.resizable().scaledToFit() }
                            else { ZStack { Color.secondary.opacity(0.15); ProgressView() }.frame(height: 280) }
                        }.background(Color.white).clipShape(RoundedRectangle(cornerRadius: 28))
                        if !model.imageNote.isEmpty {
                            Text(model.imageNote).font(.caption).foregroundStyle(.secondary)
                        }
                        VStack(alignment: .leading, spacing: 10) {
                            spec(lang.t("spec_release"), model.releaseDate); spec(lang.t("spec_chip"), model.chip)
                            spec(lang.t("spec_screen"), model.screen); spec(lang.t("spec_camera"), model.camera)
                            spec(lang.t("spec_storage"), model.storage); spec(lang.t("spec_price"), model.price)
                        }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
                            .glassEffect(.regular, in: .rect(cornerRadius: 24))
                        Text(model.description).font(.body).lineSpacing(6)
                            .padding(18).frame(maxWidth: .infinity, alignment: .leading)
                            .glassEffect(.regular, in: .rect(cornerRadius: 24))
                        Text(lang.f("image_source", model.imageSource)).font(.caption2).foregroundStyle(.secondary)
                    }.padding()
                }
            }
        }
        .navigationTitle(model.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { store.toggleFavorite(model.id) } label: {
                    Image(systemName: store.favorites.contains(model.id) ? "heart.fill" : "heart")
                }.glassEffect(.regular.interactive(), in: .circle)
            }
        }
    }
    func spec(_ k: String, _ v: String) -> some View {
        HStack(alignment: .top) { Text(k).foregroundStyle(.secondary).frame(width: 96, alignment: .leading); Text(v); Spacer() }
    }
}
