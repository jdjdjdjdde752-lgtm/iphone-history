# 历代iPhone

一款介绍历代全部 iPhone 的 iOS App：从 2007 年初代到最新机型，按年份时间线浏览，支持搜索、详情（大图+参数+详细介绍）、收藏。界面适配 iOS 26 液态玻璃（Liquid Glass）UI，图标为第一代 iPhone 形象。

> 要求：iOS 26 或更高版本。

## 下载 IPA

到本仓库 **Releases** 页面下载最新 `iPhoneHistory.ipa`（未签名包，由 GitHub Actions 在 macOS 上自动打包）。

## 安装（自签）

未签名 IPA 不能直接安装，需用自己的 Apple ID 自签，三选一：

1. **AltStore / SideStore**：电脑装 AltServer（或手机装 SideStore），登录免费 Apple ID 后导入 IPA 安装；免费账号 7 天到期，需定期续签（AltStore 可自动续）。
2. **爱思助手**：电脑连接 iPhone → 工具箱 → IPA 签名 → 选本 IPA 与 Apple ID 签名后安装。
3. **巨魔 TrollStore**（如设备支持）：直接导入 IPA 安装，无 7 天限制。

安装后若提示「未受信任的开发者」，到 设置 → 通用 → VPN与设备管理 里信任对应 Apple ID。

## 自动更新（新 iPhone 出来怎么办）

- **App 端**：启动时自动从本仓库 `data/iphones.json`（GitHub raw）拉取最新数据，拉不到用内置副本。所以新机型只需更新仓库里的 JSON，**不用重新下载/重装 App**，下次打开就有了。
- **仓库端**：`.github/workflows/update-data.yml` 每周一自动检查维基型号列表页，发现数据里没有的新型号就自动开 Issue 提醒维护者补数据。
- 维护者补新机型：往 `data/iphones.json` 的 `models` 数组加一条（字段照现有条目），并同步一份到 `App/iphones.json`（内置副本），提交即可。

## 自己打包

推送 `v*` 标签或在 Actions 页手动运行 **Build IPA**，workflow 会用 XcodeGen 生成工程、xcodebuild 打未签名包、发布到 Releases。

## 数据与图片来源

- 机型参数与发布日期：综合 Apple 官网/Newsroom 与维基百科「List of iPhone models」整理，起售价为美国首发价（美元）。
- 配图：全部 55 款均为 Apple 官方白底产品图，取自 Apple Support「Identify your iPhone model」(https://support.apple.com/en-us/108044) 页面图片（cdsassets.apple.com 官方 CDN 直链加载，来源记录在数据 `imageSource` 字段；个别 PNG 为透明底，App 内以白底显示）。App 图标为第一代 iPhone 官方产品图裁切。图片版权归 Apple Inc.，本项目仅作非商业回顾展示。
- 本项目为非官方粉丝作品，与 Apple Inc. 无关。iPhone 为 Apple Inc. 商标。
