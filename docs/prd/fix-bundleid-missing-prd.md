# JotJotApp Bundle Identifier 缺失修复 PRD

## 目标

修复 JotJotApp 在 iOS 模拟器运行时因缺少 `CFBundleIdentifier` 导致 BackboardServices 报错的问题，使 App 能在模拟器中正常启动并响应 HID 事件（触摸、按键等），不出现 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误。

## 问题分析

### 根因

SwiftPM 的 `executableTarget` 在构建 iOS 目标时，自动生成的 Info.plist 仅包含 `CFBundleDevelopmentRegion`（值为 `zh-Hans`），不包含 `CFBundleIdentifier`。iOS 模拟器的 BackboardServices 在注册 HID 事件时依赖主 Bundle 的 `CFBundleIdentifier`，找不到即触发报错：

```
failure in void __BKSHIDEvent__BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__(NSBundle *__strong)
(BKSHIDEvent.m:92) : missing bundleID for main bundle NSBundle
</Users/ericchen/Library/Developer/Xcode/DerivedData/JotJot-.../Build/Products/Debug-iphonesimulator> (loaded): {}
```

### 影响范围

- iOS 模拟器上 App 可启动，但 BackboardServices 报错可能影响触摸事件分发和调试体验
- macOS 目标不受此问题影响（BackboardServices 仅存在于 iOS）
- 不影响 `JotJotCore` 和 `JotJotIntents` 模块

## 用户场景

1. 开发者在 Xcode 中选择 JotJotApp scheme，以 iOS 模拟器为目标运行 App，期望 App 正常启动并可交互，但控制台出现 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误日志。
2. 开发者在模拟器中点击 App 界面时，因 HID 事件注册异常导致触摸响应不稳定或延迟。
3. CI/CD 环境在 iOS 模拟器上运行自动化 UI 测试时，因 bundle ID 缺失导致测试框架无法正确识别 App 进程。
4. 后续测试 agent 和美术 agent 需要基于正常的模拟器环境完成功能测试和界面验收。

## 功能范围

本次需求聚焦 `CFBundleIdentifier` 缺失修复，范围包括：

- 为 `JotJotApp` 可执行目标提供包含 `CFBundleIdentifier` 的 Info.plist，使 iOS 模拟器的 BackboardServices 能正确注册 HID 事件。
- 确保 `CFBundleIdentifier` 的值稳定且符合反向域名规范，与 `Package.swift` 中的 package name 或显式配置一致。
- 确保 Info.plist 中同时包含必要的其他键（如 `CFBundleName`、`CFBundleExecutable`），保证 iOS 模拟器对 App Bundle 的完整识别。
- 保持 SwiftPM only 架构，不引入手写 `.xcodeproj`。
- 确保 `swift build` 命令行构建和 Xcode 构建均能正确嵌入 Info.plist。
- 保持 `JotJotCore` 和 `JotJotIntents` 作为支撑模块被 `JotJotApp` 正常依赖，不改变模块依赖关系。

本次需求不要求改变任何 App 内业务功能或用户界面。

## 交互/运行规则

- 本修复不涉及任何用户界面或交互流程变更。
- 修复后的预期行为：开发者在 Xcode 中 Run JotJotApp 到 iOS 模拟器时，控制台不再出现 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误，App 启动后触摸交互正常响应。
- App 启动后仍进入现有 `JotJotApp` 的 SwiftUI 根场景和 `AppShellView`，不得改变首页、Tab、导航或数据注入流程。
- macOS 目标构建和运行不应受 Info.plist 新增键值影响。

## 验收标准

1. `JotJotApp` 构建产物的 Info.plist 中包含 `CFBundleIdentifier`，值非空且格式合规（如 `com.jotjot.app` 或与 package name 匹配的标识符）。
2. 在 iOS 模拟器上运行 JotJotApp 后，控制台不再出现 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误。
3. App 在 iOS 模拟器中启动后，触摸交互（点击、滑动）响应正常，无延迟或无响应现象。
4. `swift build` 命令行构建成功，不因 Info.plist 变更引入编译错误。
5. `JotJotCoreTests` 全部通过，核心解析、存储、预算和统计逻辑不因修复发生回归。
6. macOS 目标构建和运行不受影响。
7. `Package.swift` 中 `JotJotApp` 的 target 类型仍为 `executableTarget` 或等效声明，不退化为普通 library target。

## 边界情况

- **SwiftPM 自动生成覆盖**：如果 SwiftPM 在某些工具链版本下自动生成包含 `CFBundleIdentifier` 的 Info.plist，手动提供的 Info.plist 应能正确合并或覆盖，不产生键值冲突。
- **Xcode 缓存**：如果 Xcode 因 DerivedData 缓存仍使用旧的 Info.plist，开发者需清理 DerivedData 后重新构建；此行为属于验证说明，不属于代码缺陷。
- **Build Settings 覆盖**：如果 Xcode Build Settings 中存在 `INFOPLIST_FILE` 或 `PRODUCT_BUNDLE_IDENTIFIER` 配置，手动 Info.plist 中的 `CFBundleIdentifier` 应与之一致或被正确覆盖。
- **多平台构建**：`Package.swift` 同时声明 `.iOS(.v17)` 和 `.macOS(.v14)`，Info.plist 修复不应破坏 macOS 构建。如果 SwiftPM 对不同平台生成不同的 Info.plist 处理路径，需确保两平台均正常。
- **Bundle ID 稳定性**：一旦确定 `CFBundleIdentifier` 值，后续版本不应随意变更，以免影响沙盒数据、Keychain 访问和 URL Scheme 注册（如有）。
- **增量构建**：修改 Info.plist 后的增量构建应正确检测变更并重新打包，不出现旧 Info.plist 残留。

## 不做范围

- 不修改记账解析、分类、预算、统计、存储、迁移或 App Intents 业务逻辑。
- 不新增或修改任何用户界面、交互流程、文案或导航结构。
- 不处理 App Store 发布、证书签名、真机运行或生产包分发。
- 不引入手写 `.xcodeproj`，除非架构方案证明 SwiftPM only 无法满足需求。
- 不修改 `JotJotCore` 或 `JotJotIntents` 模块代码。
- 不回滚任何与 Bundle ID 缺失修复无关的已有改动。
- 不处理因 Info.plist 变更可能影响的推送通知、Universal Links、App Groups 等能力配置（当前项目未使用这些能力）。
