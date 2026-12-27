import SwiftUI
struct ContentView: View {
    var body: some View {
        TabView {
            Tab("主页", systemImage: "house.fill") { HomeView() }
            Tab("设置", systemImage: "gearshape.fill") { SettingsView() }
        }
        .tint(.primary)
    }
}
struct HomeView: View {
    @EnvironmentObject var store: Store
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
                                        Text("\(year) 年").font(.title3.bold())
                                        Spacer()
                                        Text("\(filtered.filter { $0.year == year }.count) 款").font(.caption).foregroundStyle(.secondary)
                                    }.padding(.horizontal, 4)
                                }
                            }
                            if filtered.isEmpty {
                                Text("没有找到机型").foregroundStyle(.secondary).padding(.top, 60)
                            }
                        }.padding()
                    }
                }
            }
            .navigationTitle("历代iPhone")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "搜索机型 / 芯片 / 年份")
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
    @AppStorage("themeMode") private var themeMode: ThemeMode = .system
    @State private var checking = false
    @State private var status = ""
    @State private var confirmClear = false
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
                            card("外观") {
                                Picker("主题", selection: $themeMode) {
                                    ForEach(ThemeMode.allCases, id: \.self) { mode in
                                        Label(mode.label, systemImage: mode.icon).tag(mode)
                                    }
                                }.pickerStyle(.segmented)
                                Text("跟随系统时随手机深色/浅色模式自动切换").font(.caption).foregroundStyle(.secondary)
                            }
                            card("收藏") {
                                row("已收藏机型", "\(store.favorites.count) 款")
                                Button(role: .destructive) { confirmClear = true } label: {
                                    Label("清空收藏", systemImage: "trash")
                                }.disabled(store.favorites.isEmpty)
                            }
                            card("数据更新") {
                                row("机型总数", "\(store.models.count) 款")
                                row("数据版本", "v\(store.dataVersion)")
                                if !store.dataUpdatedAt.isEmpty { row("数据更新于", store.dataUpdatedAt) }
                                Button {
                                    checking = true; status = ""
                                    Task {
                                        await store.refreshRemote()
                                        checking = false
                                        status = "已检查，当前共 \(store.models.count) 款（数据 v\(store.dataVersion)）"
                                    }
                                } label: {
                                    if checking { ProgressView() } else { Label("检查更新", systemImage: "arrow.triangle.2.circlepath") }
                                }.disabled(checking)
                                if !status.isEmpty { Text(status).font(.caption).foregroundStyle(.secondary) }
                                Text("出新 iPhone 后更新仓库数据文件，App 拉取即自动新增，无需重装").font(.caption).foregroundStyle(.secondary)
                            }
                            card("存储") {
                                Button {
                                    URLCache.shared.removeAllCachedResponses()
                                    status = "图片缓存已清除"
                                } label: { Label("清除图片缓存", systemImage: "photo.badge.arrow.down") }
                            }
                            card("作者") {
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
                            card("关于") {
                                row("App 版本", appVersion)
                                row("机型与配图来源", "Apple 官方")
                                Link(destination: URL(string: "https://github.com/\(AppConfig.repoOwner)/\(AppConfig.repoName)")!) {
                                    Label("GitHub 仓库", systemImage: "chevron.left.forwardslash.chevron.right")
                                }
                            }
                        }.padding()
                    }
                }
            }
            .navigationTitle("设置")
            .confirmationDialog("清空全部收藏？", isPresented: $confirmClear, titleVisibility: .visible) {
                Button("清空收藏", role: .destructive) { store.clearFavorites() }
                Button("取消", role: .cancel) {}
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
                Text("\(model.screen) · \(model.price) 起").font(.caption).foregroundStyle(.secondary).lineLimit(1)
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
                            spec("发布日期", model.releaseDate); spec("芯片", model.chip)
                            spec("屏幕", model.screen); spec("摄像头", model.camera)
                            spec("存储", model.storage); spec("起售价", model.price)
                        }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
                            .glassEffect(.regular, in: .rect(cornerRadius: 24))
                        Text(model.description).font(.body).lineSpacing(6)
                            .padding(18).frame(maxWidth: .infinity, alignment: .leading)
                            .glassEffect(.regular, in: .rect(cornerRadius: 24))
                        Text("图片来源：\(model.imageSource)").font(.caption2).foregroundStyle(.secondary)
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
        HStack(alignment: .top) { Text(k).foregroundStyle(.secondary).frame(width: 72, alignment: .leading); Text(v); Spacer() }
    }
}
