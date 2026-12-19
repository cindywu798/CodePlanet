# 码趣星 · 小学编程大冒险 (CodePlanet)

一款使用纯原生 **SwiftUI** 开发的面向小学 1–6 年级（贴合中国《义务教育信息科技课程标准》与 CSTA K–5 / AI 素养）的游戏化编程与 AI 启蒙 iOS App（零第三方依赖，支持 iPhone 与 iPad，iOS 16.0+，已配齐 **Xcode Cloud / TestFlight** 归档配置与 Apple 隐私清单，支持简体中文 / English 一键切换）。

- **显示名称**: `码趣星` (`CodePlanet`)
- **Bundle Identifier**: `com.cindy.CodePlanet`
- **Apple Team ID**: `G52H23284U`
- **目标设备**: iPhone & iPad (`iOS 16.0+`)
- **主入口**: `CodePlanet.xcodeproj`（Scheme: `CodePlanet`）

## 核心亮点

- **全小学 1–6 年级 12 单元 · 36 关编程星球冒险（全部关卡经引擎模拟验证 100% 可解）**：
  - **一年级（启蒙指令星）**：图标顺序指令、转向与路径规划、跳跃跨河、人生第一个 Debug 捉虫体验。
  - **二年级（循环魔法星）**：计数循环（Repeat）提炼规律、台阶与方阵巡逻、机关开关与激光门、边界计数 Debug。
  - **三年级（条件判断星）**：`如果 / 否则` 条件分支、墙壁/小河/开关多传感器、量子传送门跃迁。
  - **四年级（函数工坊星）**：自定义魔法函数 `F1` 封装与复用、循环调用函数、改一处修全局的函数除虫。
  - **五年级（双语代码星）**：**积木 ↔ 真代码双视图默认开启**（实时同步生成语法高亮 **Python / Swift** 代码并逐行高亮执行！）、`while not bit.at_goal()` 循环与嵌套双循环。
  - **六年级（AI 未来星）**：自主避障智能体策略、多传感器联动、任务拆解 Prompt 思维、交互式 **AI 分类训练实验室** 与银河毕业大考。
- **真实可执行图形化积木引擎 + 实时单步调试器**：
  - 支持主程序 `Main` + 自定义函数 `F1`、嵌套循环、嵌套 `If/Else`、5 种传感器状态，内置防死循环保护（120 步/递归深度上限）与通俗中文/英文故障诊断提示。
  - 支持 **1× / 2× 动画运行** 与 **单步调试（Step）**，执行时同时高亮当前积木与 Python/Swift 对应代码行。
- **自由创作工坊（Creative Studio）**：
  - 6×6 交互地图画板（星砖、陨石、小河、星晶、开关、激光门、传送门、终点与可旋转起点），内置 4 套创意模板、全 10 种积木解锁、一键复制生成的 Python/Swift 代码，并可本地保存最多 12 个自创作品。
- **编程挑战营（Coding Arena）**：
  - **每日一题（Daily Challenge）**：按日期 `YYYY-MM-DD` 确定性出题的每日算法挑战。
  - **AI 分类训练实验室（AI Mini-Lab）**：3 套真实情境数据集（环保垃圾分拣 / 太空矿石探测 / 智能果园成熟度），亲手贴标签、实时观察 2D 特征脑图决策分界线，并用全新未知样本测试 AI 准确率，直观理解“数据质量决定 AI 能力”。
  - **Debug 捉虫特训营**：6 道精选故障代码关卡，修复即可免费恢复红心。
  - **60 秒思维闪电赛**：覆盖算法、二进制、Python、AI 素养与数字安全的趣味快问快答。
- **机器宠伙伴「比特 (Bit)」养成与装扮**：
  - 纯 SwiftUI 手绘矢量动画小机器人，支持 5 阶成长进化（纸盒小比特 → 银河算法王）、能量电池充能喂养与 6 件实时可穿戴装扮（极客眼镜、像素围巾、天线王冠、星际护目、星辰披风、AI 光环）。
- **成长档案与合规配置**：
  - 近 7 天编程通关柱状图、1–6 年级能力图谱、12 枚荣誉勋章、中英双语一键切换；内置 `AVAudioEngine` 程序化合成音效与 `UIKit` 震动触感；完整配置 `PrivacyInfo.xcprivacy`（`UserDefaults` `CA92.1`）、`ITSAppUsesNonExemptEncryption = false` 与 1024×1024 不透明 RGB AppIcon。

## 网页交互预览

仓库内置 [`WebPreview/index.html`](WebPreview/index.html)，直接在浏览器打开即可体验完整的 1–6 年级 36 关积木/Python 双屏闯关、自由创作工坊、AI 分类训练实验室、每日一题、Debug 捉虫营与机器宠比特装扮系统。

## 全自动构建与上传 TestFlight（GitHub Actions · 免 Mac · 免 Xcode Cloud）

本仓库已内置 [`.github/workflows/testflight.yml`](.github/workflows/testflight.yml)、[`ExportOptions.plist`](ExportOptions.plist) 与 [`scripts/asc_helper.py`](scripts/asc_helper.py)，采用 **GitHub Actions (`macos-15`) + Apple Cloud Signing**（无需 `.p12` 证书与描述文件）：

- **Bundle ID 已自动注册**：`com.cindy.CodePlanet` 已通过 App Store Connect API 注册完毕。
- **首次建 App（仅需 15 秒，Apple API 限制）**：
  1. 打开 [App Store Connect → Apps](https://appstoreconnect.apple.com/apps) 点击 **+ → New App**。
  2. 平台选 **iOS**，名称填 **码趣星**，Bundle ID 直接选中已自动注册的 `com.cindy.CodePlanet`，SKU 填 `codeplanet`，点击 **Create**。
  3. 前往本仓库 **Actions → Build & Deploy to TestFlight** 点击 **Run workflow**（或之后任意 `git push main`），即可全自动完成 Release 编译、Cloud Signing 签名、递增 Build 号、上传 TestFlight 并开启内部测试！

## 通过 Mac 的 Xcode 本地运行

1. 克隆本仓库并用 Xcode 15+ 打开 `CodePlanet.xcodeproj`。
2. 选择 iPhone / iPad 模拟器或真机运行即可。
