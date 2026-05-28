# JotJotApp iOS Simulator Run PRD

## 目标

修复 JotJot 在 Xcode/SwiftPM 中“构建成功但没有调起 iOS 模拟器”的工程配置问题，使 `JotJotApp` 能作为可运行的 iOS App scheme 被选择、构建、安装并启动到 iOS 模拟器。

当前仓库为 SwiftPM only 项目，没有手写 `.xcodeproj` 或 `.xcworkspace`，仅存在 SwiftPM 自动生成的 `.swiftpm/xcode/package.xcworkspace`。`Package.swift` 中 `JotJotApp` 当前被声明为 library product 和普通 target，导致它更像可编译模块，而不是 Xcode 可直接运行的 App 入口。本需求仅定义运行能力目标和验收标准，不包含代码实现方案。

## 用户场景

1. 开发者在 Xcode 打开 JotJot SwiftPM package 或 `.swiftpm/xcode/package.xcworkspace` 后，选择 `JotJotApp` 相关 scheme，希望点击 Run 后启动 iOS 模拟器进行调试。
2. 开发者发现 Xcode 构建成功，但没有出现安装 App、启动模拟器或进入 App 首页的行为，需要将 `JotJotApp` 配置为可运行目标。
3. 开发者需要在模拟器中继续验证 JotJot 首页、统计、流水和预算等现有界面，但当前工程配置阻塞了运行调试。
4. 后续测试 agent 和美术 agent 需要基于可运行的 iOS 模拟器环境完成测试和界面验收。

## 功能范围

本次需求聚焦 SwiftPM/Xcode 运行配置，范围包括：

- 检查并修正 `Package.swift` 中 `JotJotApp` 的 product/target 声明，使其符合 SwiftPM 可运行 App 目标的要求。
- 确保 `Sources/JotJotApp/JotJotApp.swift` 中现有 `@main` SwiftUI App 入口继续作为应用启动入口。
- 确保 Xcode 中可以选择可运行的 `JotJotApp` scheme，并以 iOS 模拟器作为运行目的地启动。
- 确保构建后 App 可以安装到 iOS 模拟器并进入现有根视图。
- 保持 `JotJotCore` 和 `JotJotIntents` 作为支撑模块被 `JotJotApp` 正常依赖。
- 更新必要的工程说明或验证说明，帮助开发者理解 SwiftPM only 项目的运行入口。

本次需求不要求改变任何 App 内业务功能。

## 交互/运行规则

- 开发者在 Xcode 中点击 Run 时，预期行为应是启动选中的 iOS 模拟器、安装 `JotJotApp`，并打开 App。
- App 启动后仍进入现有 `JotJotApp` 的 SwiftUI 根场景和 `AppShellView`，不得改变首页、Tab、导航或数据注入流程。
- 如果模拟器尚未启动，Xcode 应能按正常 iOS App 运行流程拉起模拟器。
- 如果 Xcode 没有自动刷新 SwiftPM scheme，允许开发者重新打开 package/workspace 或重置 Package 缓存；这属于验证说明，不属于产品行为。
- SwiftPM 命令行构建仍应可以验证核心编译状态，但命令行 `swift build` 本身不等同于“安装并启动 iOS 模拟器”。
- `JotJotApp` 的可运行配置应面向 iOS App，不应为了运行模拟器而引入 macOS App 行为或桌面专用入口。

## 验收标准

- `Package.swift` 中 `JotJotApp` 不再仅作为 library product/普通 library target 暴露，而是具备 Xcode/SwiftPM 可识别的可运行 App 目标配置。
- 在 Xcode 中打开当前 SwiftPM 项目后，可以选择 `JotJotApp` 相关可运行 scheme。
- 选择 iOS 模拟器作为运行目的地并点击 Run 后，Xcode 能完成构建、安装并启动 `JotJotApp`。
- 启动后的 App 能进入现有 JotJot 根界面，不出现因 product/target 类型调整导致的启动崩溃。
- `JotJotCoreTests` 仍可通过，现有核心解析、存储、预算和统计逻辑不因运行配置调整发生回归。
- `JotJotCore`、`JotJotIntents`、`JotJotApp` 之间的依赖关系保持清晰，不能通过复制代码或绕过模块依赖来解决运行问题。
- 构建或运行验证报告中应区分“SwiftPM 编译成功”和“Xcode 安装并启动到 iOS 模拟器成功”。

## 边界情况

- 如果 Xcode 因缓存仍显示旧 scheme，应记录重新打开 package/workspace、清理 DerivedData 或刷新 Package 的操作结果，但不应将缓存问题误判为代码功能缺陷。
- 如果 SwiftPM 对 iOS executable/App target 的支持与当前工具链存在限制，架构师 agent 应评估最小可行的工程结构调整，并保持 SwiftPM only 优先；如必须引入 Xcode 工程，应作为风险和替代方案单独说明，不在本需求中默认要求。
- 如果修正运行目标后暴露新的编译错误或签名/Bundle 配置错误，应按阻塞程度记录；只有与“可运行 App scheme/安装启动”直接相关的问题属于本需求闭环范围。
- 如果当前环境没有可用 iOS 模拟器或 Xcode 命令行工具不可用，测试 agent 应记录环境阻塞，并给出可在有模拟器环境中复验的步骤。
- 如果 App 启动后出现既有业务页面数据为空、预算为空或无历史流水，这不属于本需求缺陷，除非影响 App 启动或根界面展示。

## 不做范围

- 不重构首页、统计页、流水页、预算页或任何业务 UI。
- 不修改记账解析、分类、预算、统计、存储、迁移或 App Intents 业务逻辑。
- 不新增自动记账、快捷指令、Siri 或分享菜单能力。
- 不引入新的产品文案、弹窗、引导页、设置页或调试 UI。
- 不要求将项目改造成完整手写 `.xcodeproj`，除非后续架构方案证明 SwiftPM only 无法满足可运行 iOS App 目标。
- 不处理 App Store 发布、证书签名、TestFlight、真机运行或生产包分发。
- 不回滚任何与当前运行配置问题无关的已有改动。
