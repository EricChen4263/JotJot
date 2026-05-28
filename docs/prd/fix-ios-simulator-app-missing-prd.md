# JotJotApp iOS 模拟器主屏幕 App 缺失修复 PRD

## 目标

修复 JotJotApp 在 iOS 模拟器上构建运行成功、但主屏幕找不到 App 图标的问题，使 App 以标准 `.app` bundle 结构安装到模拟器，SpringBoard 能正确识别并在主屏幕展示 JotJot 图标。

本需求是上一轮 "Bundle Identifier 缺失修复" 的延续。上一轮已通过 `-sectcreate` 链接器标志将 Info.plist 嵌入可执行文件，消除了 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 报错，但暴露了更深层问题：SwiftPM 的 `executableTarget` 只生成裸可执行文件，不生成 iOS 所需的 `.app` bundle 目录结构，导致模拟器 SpringBoard 无法识别此 App。

## 前置条件：上一轮已完成的改动

以下改动已在上一轮修复中实施，本需求基于这些改动继续推进：

1. **`Sources/JotJotApp/Info.plist`** — 新增文件，包含 `CFBundleIdentifier = com.jotjot.JotJotApp` 及其他必要键值（CFBundleName、CFBundleExecutable、CFBundlePackageType 等）。
2. **`Package.swift`** — `JotJotApp` 的 `executableTarget` 增加了 `linkerSettings`，通过 `-Xlinker -sectcreate` 将 Info.plist 嵌入 `__TEXT,__info_plist` section。

这两项改动本身正确，解决了 bundle identifier 缺失问题，但不足以让 App 出现在模拟器主屏幕——因为根本问题在于缺少 `.app` bundle 结构。

## 问题分析

### 新问题

iOS 模拟器主屏幕找不到 JotJotApp。Xcode 能通过 ⌘R 运行此裸可执行文件（这是 Xcode 的特殊处理），但 App 不会出现在模拟器主屏幕上，也无法通过模拟器桌面图标启动。

### 根因

SwiftPM 的 `executableTarget` **不会生成 `.app` bundle**。构建产物目录中只有裸可执行文件 `JotJotApp`，没有 `JotJotApp.app` 目录。iOS 模拟器的 SpringBoard 只注册 `.app` bundle 结构的应用，裸二进制不会被识别为 App。

标准 `.app` bundle 结构如下：

```
JotJotApp.app/
├── Info.plist
├── JotJotApp              # 可执行文件
├── _CodeSignature/
│   └── CodeResources
└── PkgInfo
```

SwiftPM 的 `executableTarget` 只生成 `JotJotApp` 可执行文件，不创建上述目录结构、不拷贝 Info.plist、不生成 PkgInfo、不做代码签名目录。这是 SwiftPM 在 iOS 平台上的已知限制。

### 影响范围

- iOS 模拟器主屏幕无 App 图标，无法从桌面启动
- `xcrun simctl listapps` 中不出现 JotJotApp
- 后续测试、UI 验收、自动化 UI 测试均无法正常进行
- macOS 目标不受影响（macOS 可直接运行裸可执行文件）

## 用户场景

1. **开发者日常调试**：开发者在 Xcode 中 Run JotJotApp 到 iOS 模拟器，App 运行正常，但回到模拟器主屏幕找不到 App 图标。开发者希望像其他 iOS App 一样，能在主屏幕看到 JotJot 图标并点击启动。

2. **多 App 并行测试**：开发者需要在模拟器中同时运行多个 App 进行交互测试，但 JotJotApp 不在主屏幕上，无法像正常 App 那样切回前台。

3. **自动化 UI 测试**：CI/CD 环境在 iOS 模拟器上运行自动化 UI 测试时，测试框架通过 `simctl install` 或 SpringBoard 查找 App，因缺少 `.app` bundle 导致安装和查找失败。

4. **UI 验收与截图**：测试 agent 和美术 agent 需要在模拟器主屏幕确认 App 图标存在、名称正确，并基于正常的模拟器环境完成功能测试和界面验收截图。

5. **模拟器重启后恢复**：开发者重启 iOS 模拟器后，期望 JotJotApp 仍保留在主屏幕上（持久安装），而非每次都需要重新从 Xcode Run。

## 功能范围

本次需求聚焦生成 iOS `.app` bundle 结构，范围包括：

- 确保 JotJotApp 构建产物包含完整的 `.app` bundle 目录结构（Info.plist、可执行文件、PkgInfo、_CodeSignature 等），使 SpringBoard 能识别并注册此 App。
- 确保 `.app` bundle 中的 Info.plist 包含正确的 `CFBundleIdentifier`、`CFBundleExecutable`、`CFBundleName`、`CFBundlePackageType` 等必要键值，与上一轮修复中已创建的 Info.plist 保持一致。
- 确保构建后 App 能安装到 iOS 模拟器、出现在主屏幕、点击图标可正常启动。
- 保持 `JotJotCore` 和 `JotJotIntents` 作为支撑模块被 `JotJotApp` 正常依赖，不改变模块依赖关系。
- 评估并选择最小可行的工程结构调整方案，优先保持 SwiftPM only 架构；如确认必须引入 Xcode Project 包装，应作为最小改动引入。

本次需求不要求改变任何 App 内业务功能或用户界面。

## 可能的解决方向

以下方向供架构师评估，本 PRD 不做方案决策：

1. **引入最小 Xcode Project 包装**：创建一个极简的 `.xcodeproj`，仅包含 JotJotApp target 的 App 配置（bundle structure、signing、Info.plist 引用），其余模块仍通过 SwiftPM 管理。这是最直接的方案，因为 Xcode Project 原生支持 `.app` bundle 生成。

2. **构建后脚本生成 .app bundle**：保持 SwiftPM only 架构，通过 build phase 脚本或 CI 脚本在 `swift build` 之后手动组装 `.app` bundle 目录结构、拷贝 Info.plist、生成 PkgInfo、执行 `codesign`。此方案保持 SwiftPM only 但增加构建步骤复杂度。

3. **xcodebuild + 自定义 scheme**：利用 `xcodebuild` 的 `build-for-testing` 或自定义 build action 在构建后生成 `.app` bundle，配合 SwiftPM package 的自动 Xcode project 生成。

4. **其他方案**：架构师可根据技术调研提出更优方案。

## 交互/运行规则

- 本修复不涉及任何用户界面或交互流程变更。
- 修复后的预期行为：JotJotApp 构建安装后，iOS 模拟器主屏幕出现 JotJot 图标，点击可正常启动进入现有 `AppShellView`。
- App 启动后仍进入现有 `JotJotApp` 的 SwiftUI 根场景，不得改变首页、Tab、导航或数据注入流程。
- macOS 目标构建和运行不应受此次改动影响。
- 如果引入 Xcode Project 包装，应确保不影响 `swift build` 命令行构建核心模块的能力。
- 如果采用构建后脚本方案，应确保 Xcode Run (⌘R) 仍能一键完成构建+安装+启动。

## 验收标准

1. **App 出现在模拟器主屏幕**：JotJotApp 构建安装到 iOS 模拟器后，主屏幕可见 JotJot 图标，名称显示为 "JotJot"（与 Info.plist 中 CFBundleName 一致）。
2. **可从主屏幕启动**：点击主屏幕 JotJot 图标，App 正常启动并进入现有根视图（AppShellView），无崩溃或白屏。
3. **.app bundle 结构完整**：构建产物目录中存在 `JotJotApp.app/`，内含 Info.plist、可执行文件、PkgInfo、_CodeSignature/CodeResources 等标准 iOS App bundle 文件。
4. **Info.plist 键值正确**：`.app` bundle 内的 Info.plist 包含 `CFBundleIdentifier = com.jotjot.JotJotApp`，且 CFBundleExecutable、CFBundleName、CFBundlePackageType 等键值与上一轮修复保持一致。
5. **无 BackboardServices 报错**：运行后控制台不再出现 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误（上一轮修复效果的回归验证）。
6. **触摸交互正常**：App 在模拟器中触摸响应正常，无延迟或无响应现象。
7. **simctl 可识别**：`xcrun simctl listapps <device>` 输出中包含 `com.jotjot.JotJotApp`，bundle path 指向有效的 `.app` 目录。
8. **模块依赖不变**：`JotJotCoreTests` 全部通过，核心逻辑不因工程结构调整发生回归。
9. **macOS 构建不受影响**：macOS 目标的 `swift build` 和运行不因此次改动而失败。
10. **构建流程可复现**：清除 DerivedData 和 `.build` 后，完整构建流程仍可正确生成 `.app` bundle 并安装到模拟器。

## 边界情况

- **Xcode 缓存**：引入 Xcode Project 包装或修改构建配置后，Xcode 可能因 DerivedData 缓存使用旧配置，需清理后重新构建。此行为属于验证说明，不属于代码缺陷。
- **SwiftPM 自动生成 Xcode 项目的冲突**：如果引入手写 `.xcodeproj`，需确认其与 `.swiftpm/xcode/package.xcworkspace` 不冲突，开发者打开正确的 workspace/project 可正常工作。
- **代码签名**：模拟器安装 `.app` bundle 需要 ad-hoc 签名（`codesign -s -`），需确保构建流程包含此步骤；真机签名不在本需求范围内。
- **增量构建**：修改 Info.plist 或工程配置后的增量构建应正确检测变更，不出现旧 bundle 残留或 Info.plist 不更新。
- **模拟器重启**：重启 iOS 模拟器后，App 应仍保留在主屏幕上（持久安装），不需要重新从 Xcode Run。
- **多平台构建**：`Package.swift` 同时声明 `.iOS(.v17)` 和 `.macOS(.v14)`，此次改动不应破坏 macOS 构建。
- **Bundle ID 稳定性**：`CFBundleIdentifier` 值 `com.jotjot.JotJotApp` 已在上一轮修复中确定，本次不应变更，以免影响沙盒数据和 Keychain 访问。

## 不做范围

- 不修改记账解析、分类、预算、统计、存储、迁移或 App Intents 业务逻辑。
- 不新增或修改任何用户界面、交互流程、文案或导航结构。
- 不处理 App Store 发布、真机运行、开发者证书签名或生产包分发。
- 不修改 `JotJotCore` 或 `JotJotIntents` 模块代码。
- 不回滚上一轮修复中已完成的 Info.plist 和 linkerSettings 改动。
- 不处理推送通知、Universal Links、App Groups、URL Scheme 等能力配置（当前项目未使用这些能力）。
- 不引入完整的 Xcode 项目重构（如将全部模块迁移到手写 .xcodeproj），仅做最小改动以满足 `.app` bundle 生成。
