# JotJotApp iOS Simulator Run Test Report

## 测试范围

依据 `docs/prd/run-ios-simulator-prd.md`，本轮测试聚焦 SwiftPM/Xcode 运行配置验收：

- `Package.swift` 中 `JotJotApp` product/target 是否具备可运行目标配置。
- `Sources/JotJotApp/JotJotApp.swift` 是否存在唯一 SwiftUI App 入口。
- App 入口是否仍进入现有 `AppShellView`，并保持 `LedgerAppStore` 注入流程。
- `JotJotCore`、`JotJotIntents`、`JotJotApp` 模块依赖是否保持清晰。
- 尝试 SwiftPM/Xcode/Simulator 命令验证，并区分配置检查、编译验证、安装启动验证。
- 本需求不覆盖 UI、业务逻辑、App Intents 能力、发布签名、真机运行或 App Store 分发。

## 测试环境

- 项目路径：`/Users/ericchen/Code/GitHub/JotJot`
- 当前日期：2026-05-27
- 工具链观测：命令输出显示使用 `/Applications/Xcode.app/Contents/Developer` 与 `XcodeDefault.xctoolchain`
- 重要限制：当前 Codex 沙箱无法访问用户级 SwiftPM/clang cache、CoreSimulatorService 日志和模拟器服务；沙箱外重试审批超时，未取得完整编译或模拟器启动验证结果。

## 测试用例与结果

| ID | 用例 | 步骤 | 期望 | 结果 |
| --- | --- | --- | --- | --- |
| TC-01 | PRD 读取 | 查看 `docs/prd/run-ios-simulator-prd.md` | 测试范围按 PRD 建立 | PASS |
| TC-02 | product 类型检查 | 查看 `Package.swift` 第 12-16 行 | `JotJotApp` 为 `.executable` | PASS |
| TC-03 | target 类型检查 | 查看 `Package.swift` 第 23-26 行 | `JotJotApp` 为 `.executableTarget` | PASS |
| TC-04 | 模块依赖检查 | 查看 `Package.swift` 第 23-26 行 | `JotJotApp` 依赖 `JotJotCore`、`JotJotIntents`，未复制或绕过模块 | PASS |
| TC-05 | 唯一入口检查 | 执行 `rg -n "@main" Sources Package.swift Tests` | 仅存在一个 `@main` | PASS |
| TC-06 | 根视图入口检查 | 查看 `Sources/JotJotApp/JotJotApp.swift` 第 10-13 行 | 入口仍进入 `AppShellView()` 并注入 `store` | PASS |
| TC-07 | 旧 library 配置排查 | 执行 `rg -n "\\.library\\(name: \\"JotJotApp\\"|\\.target\\(name: \\"JotJotApp\\"" Package.swift` | 不再存在 `JotJotApp` 的 library product/普通 target 声明 | PASS |
| TC-08 | SwiftPM manifest 验证 | 执行 `swift package describe` | manifest 可解析，能识别 executable product | BLOCKED |
| TC-09 | SwiftPM 编译验证 | 执行 `swift build` | 构建成功 | BLOCKED |
| TC-10 | 单元测试回归 | 执行 `CLANG_MODULE_CACHE_PATH=.build/clang-module-cache swift test` | `JotJotCoreTests` 通过 | BLOCKED |
| TC-11 | 模拟器可用性 | 执行 `xcrun simctl list devices booted` | 能连接 CoreSimulatorService 并枚举已启动模拟器 | BLOCKED |
| TC-12 | Xcode workspace 列表 | 执行 `xcodebuild -list -workspace .swiftpm/xcode/package.xcworkspace` | 可列出 workspace/scheme | BLOCKED |

## 通过项

- `Package.swift` 第 15 行为 `.executable(name: "JotJotApp", targets: ["JotJotApp"])`，符合 PRD 对可运行 product 的静态配置要求。
- `Package.swift` 第 23-26 行为 `.executableTarget(name: "JotJotApp", dependencies: ["JotJotCore", "JotJotIntents"])`，符合 PRD 对可运行 target 和依赖清晰性的要求。
- `rg -n "@main" Sources Package.swift Tests` 只返回 `Sources/JotJotApp/JotJotApp.swift:5:@main public struct JotJotApp: App`，当前源码和测试范围内入口唯一。
- `Sources/JotJotApp/JotJotApp.swift` 第 10-13 行仍通过 `WindowGroup { AppShellView().environmentObject(store) }` 进入现有根视图，没有改变首页、Tab、导航或数据注入流程。
- 本轮静态检查未发现为解决运行配置而复制 `JotJotCore` / `JotJotIntents` 代码或绕过模块依赖。

## 失败项与阻塞项

### BLOCKED-01：SwiftPM manifest/编译验证被沙箱权限阻塞

影响用例：TC-08、TC-09、TC-10

复现步骤：

1. 在项目根目录执行 `swift package describe`。
2. 在项目根目录执行 `swift build`。
3. 在项目根目录执行 `CLANG_MODULE_CACHE_PATH=.build/clang-module-cache swift test`。

实际结果：

- `swift package describe` 退出码 1，核心错误为：
  - `error opening '/Users/ericchen/.cache/clang/ModuleCache/Swift-5SCGS38H536W.swiftmodule' for output`
  - `/Users/ericchen/.cache/clang/ModuleCache: Operation not permitted`
  - `unable to load standard library for target 'arm64-apple-macosx14.0'`
- `swift build` 退出码 1，同样在 manifest 阶段因为 `/Users/ericchen/.cache/clang/ModuleCache` 写入权限失败。
- `CLANG_MODULE_CACHE_PATH=.build/clang-module-cache swift test` 退出码 1，核心错误为：
  - `sandbox-exec: sandbox_apply: Operation not permitted`

严重程度：P1 环境阻塞。它阻止测试 agent 在当前沙箱中证明 SwiftPM manifest、编译和单元测试通过，但错误表现来自本地权限/沙箱，不足以判定产品配置失败。

### BLOCKED-02：沙箱外验证审批超时

影响用例：TC-08、TC-09、TC-10

复现步骤：

1. 按权限规则请求沙箱外运行 `swift package describe`。
2. 按权限规则请求沙箱外运行 `swift build`。
3. 按权限规则请求沙箱外运行 `CLANG_MODULE_CACHE_PATH=.build/clang-module-cache swift test`。
4. 对 `swift package describe` 进行一次重试。

实际结果：

- 审批均返回自动 review 超时：
  - `The automatic permission approval review did not finish before its deadline.`

严重程度：P1 环境阻塞。无法取得沙箱外验证证据。

### BLOCKED-03：CoreSimulatorService 在当前环境不可用

影响用例：TC-11、TC-12

复现步骤：

1. 执行 `xcrun simctl list devices booted`。
2. 执行 `xcodebuild -list -workspace .swiftpm/xcode/package.xcworkspace`。

实际结果：

- `xcrun simctl list devices booted` 退出码 1，核心错误为：
  - `CoreSimulatorService connection became invalid`
  - `Error opening log file ... Operation not permitted`
  - `Unable to locate device set`
  - `Connection refused`
- `xcodebuild -list -workspace .swiftpm/xcode/package.xcworkspace` 退出码 66，核心错误包含：
  - `CoreSimulatorService connection became invalid`
  - `Error opening log file ... Operation not permitted`
  - `xcodebuild: error: '.swiftpm/xcode/package.xcworkspace' is not a workspace file.`

补充观察：

- `.swiftpm/xcode/package.xcworkspace/contents.xcworkspacedata` 文件存在，内容为标准 `<Workspace version="1.0">` 结构。
- 当前命令行无法证明 Xcode UI 中的 scheme 是否可运行，也无法证明安装并启动到 iOS 模拟器成功。

严重程度：P1 环境阻塞。它直接阻止模拟器启动验收，但当前证据不足以归因为代码实现缺陷。

## 结论

测试结论：条件通过 / 需用户在 Xcode 中复验。

已通过的部分：

- 静态配置验收通过：`JotJotApp` 已从 library product/普通 target 调整为 executable product/executable target。
- 启动入口静态验收通过：`@main` 当前唯一，且仍进入 `AppShellView()` 并注入 `LedgerAppStore`。
- 依赖结构静态验收通过：`JotJotApp` 继续依赖 `JotJotCore` 与 `JotJotIntents`，未发现绕过模块依赖的实现。

尚未通过实机/命令证明的部分：

- 未能证明 `swift package describe` 成功。
- 未能证明 `swift build` 成功。
- 未能证明 `JotJotCoreTests` 通过。
- 未能证明 Xcode 中存在可运行 `JotJotApp` scheme。
- 未能证明选择 iOS 模拟器后可以构建、安装并启动 App。
- 未能证明启动后模拟器实际进入现有根界面。

建议用户在本机 Xcode 中复验：

1. 关闭并重新打开 JotJot package 或 `.swiftpm/xcode/package.xcworkspace`。
2. 如 scheme 未刷新，执行 Reset Package Caches 或清理 DerivedData 后重开。
3. 选择 `JotJotApp` scheme。
4. 选择一个 iOS Simulator 作为运行目的地。
5. 点击 Run，确认 Xcode 完成构建、安装并启动 App。
6. 启动后确认进入现有 `AppShellView` 根界面，底部 Tab 和页面结构无运行配置引入的回归。
7. 在非沙箱终端运行 `swift package describe`、`swift build`、`CLANG_MODULE_CACHE_PATH=.build/clang-module-cache swift test`，确认 SwiftPM 编译与 `JotJotCoreTests` 回归结果。
