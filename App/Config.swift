import Foundation
enum AppConfig {
    // 改成你的 GitHub 仓库后，App 启动会自动拉取最新数据（新机型只改 data/iphones.json 即可，无需重装）
    static let repoOwner = "jdjdjdjdde752-lgtm"
    static let repoName = "iphone-history"
    static var remoteDataURL: URL? {
        URL(string: "https://raw.githubusercontent.com/\(repoOwner)/\(repoName)/main/data/iphones.json")
    }
}
