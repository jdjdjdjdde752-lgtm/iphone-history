import Foundation
struct IPhoneData: Codable { let version: Int; let updatedAt: String; let models: [IPhoneModel] }
struct IPhoneModel: Codable, Identifiable, Hashable {
    let id: Int; let name: String; let year: Int; let releaseDate: String
    let chip: String; let screen: String; let camera: String; let storage: String
    let price: String; let description: String; let imageURL: String
    let imageNote: String; let imageSource: String
}
@MainActor final class Store: ObservableObject {
    @Published var models: [IPhoneModel] = []
    @Published var dataVersion: Int = 0
    @Published var dataUpdatedAt: String = ""
    @Published var favorites: Set<Int> = Set(UserDefaults.standard.array(forKey: "favorites") as? [Int] ?? [])
    init() { loadBundled() }
    func loadBundled() {
        if let url = Bundle.main.url(forResource: "iphones", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(IPhoneData.self, from: data) {
            models = decoded.models; dataVersion = decoded.version; dataUpdatedAt = decoded.updatedAt
        }
    }
    func refreshRemote() async {
        guard let url = AppConfig.remoteDataURL,
              let (data, _) = try? await URLSession.shared.data(from: url),
              let decoded = try? JSONDecoder().decode(IPhoneData.self, from: data),
              !decoded.models.isEmpty else { return }
        models = decoded.models; dataVersion = decoded.version; dataUpdatedAt = decoded.updatedAt
    }
    func toggleFavorite(_ id: Int) {
        if favorites.contains(id) { favorites.remove(id) } else { favorites.insert(id) }
        UserDefaults.standard.set(Array(favorites), forKey: "favorites")
    }
}

extension Store {
    func clearFavorites() {
        favorites.removeAll()
        UserDefaults.standard.set([Int](), forKey: "favorites")
    }
}
