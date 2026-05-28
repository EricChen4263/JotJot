# JotJotApp iOS Simulator Run Dev Plan

角色：架构师 agent  
依据 PRD：`docs/prd/run-ios-simulator-prd.md`  
目标：让 `JotJotApp` 在 Xcode/SwiftPM 中从“可编译 library 模块”调整为“可运行 App 入口”，使开发者可以选择 iOS 模拟器并点击 Run 启动现有 SwiftUI App。

## PRD 对齐结论

已阅读 `docs/prd/run-ios-simulator-prd.md`，对 PRD 无异议。

本方案只处理 SwiftPM/Xcode 运行配置和 SwiftUI App 进程入口，不修改首页、Tab、导航、记账解析、存储、预算、统计、App Intents 或任何业务逻辑。

二次复核发现：当前 `Package.swift` 已将 `JotJotApp` 调整为 `.executable` / `.executableTarget`，但 `Sources/JotJotApp/JotJotApp.swift` 当前声明为 `public struct JotJotApp: App`，缺少 `@main` 标记。PRD 和上一版方案中“已有 `@main public struct JotJotApp: App`”的前提不成立。因此，除了保留 executable product/target 声明外，还需要将该声明补为 `@main public struct JotJotApp: App`，使 executable target 拥有 SwiftUI App 的唯一启动入口。

## 问题判断

当前 `Package.swift` 中 `JotJotApp` 被声明为：

```swift
.library(name: "JotJotApp", targets: ["JotJotApp"])
```

以及：

```swift
.target(
    name: "JotJotApp",
    dependencies: ["JotJotCore", "JotJotIntents"]
)
```

这会让 Xcode 将 `JotJotApp` 更偏向识别为可构建模块，而不是带 `@main` 入口的可运行 product。构建成功但不调起 iOS 模拟器，符合 product/target 类型没有暴露为 executable scheme 的表现。

推荐最小变更分两部分：

1. 保持 `JotJotApp` product 为 `.executable`，target 为 `.executableTarget`。
2. 将 `Sources/JotJotApp/JotJotApp.swift` 中的 `public struct JotJotApp: App` 补为 `@main public struct JotJotApp: App`。

原因：SwiftUI App 作为 executable target 运行时必须有明确入口。`@main` 标记会让 `JotJotApp` 成为应用进程入口；没有该标记时，target 即使声明为 executable，也可能无法形成可安装启动的 iOS App 入口。现有 `JotJotCore` 和 `JotJotIntents` 继续保持 library product/普通 target。

## 涉及模块

| 模块 | 文件 | 处理方式 | 说明 |
| --- | --- | --- | --- |
| SwiftPM package 声明 | `Package.swift` | 修改 | 将 `JotJotApp` 从 library product/普通 target 调整为 executable product/executable target |
| App 启动入口 | `Sources/JotJotApp/JotJotApp.swift` | 修改 | 当前缺少 `@main`，需补为 `@main public struct JotJotApp: App`，作为 SwiftUI App 唯一入口 |
| App 根界面 | `Sources/JotJotApp/AppShellView.swift` | 不修改 | 启动后仍进入现有 `AppShellView` |
| 核心模块 | `Sources/JotJotCore` | 不修改 | 继续由 `JotJotApp` 和测试依赖 |
| Intents 模块 | `Sources/JotJotIntents` | 不修改 | 继续由 `JotJotApp` 依赖 |
| 测试模块 | `Tests/JotJotCoreTests` | 不修改 | 用于回归核心逻辑，验证配置调整没有影响业务模块 |

## Package.swift 数据结构 / 声明调整

### Products

保持：

```swift
.library(name: "JotJotCore", targets: ["JotJotCore"]),
.library(name: "JotJotIntents", targets: ["JotJotIntents"])
```

将：

```swift
.library(name: "JotJotApp", targets: ["JotJotApp"])
```

调整为：

```swift
.executable(name: "JotJotApp", targets: ["JotJotApp"])
```

### Targets

保持：

```swift
.target(name: "JotJotCore"),
.target(
    name: "JotJotIntents",
    dependencies: ["JotJotCore"]
),
.testTarget(
    name: "JotJotCoreTests",
    dependencies: ["JotJotCore"]
)
```

将：

```swift
.target(
    name: "JotJotApp",
    dependencies: ["JotJotCore", "JotJotIntents"]
)
```

调整为：

```swift
.executableTarget(
    name: "JotJotApp",
    dependencies: ["JotJotCore", "JotJotIntents"]
)
```

### 平台声明

当前 package 声明：

```swift
platforms: [
    .iOS(.v17),
    .macOS(.v14)
]
```

本需求面向 iOS 模拟器运行，不建议在本次移除 `.macOS(.v14)`，因为这可能影响现有 SwiftPM 命令行构建和开发者本地验证习惯。程序员 agent 只有在 Xcode 明确因 macOS 平台暴露导致选错运行目的地时，才应将该现象记录为风险并交回策划/架构确认，不应擅自扩大平台策略变更。

## 接口 / 组件设计

本次无业务接口变化，也不新增组件。

保持不变：

- `LedgerAppStore` 的 `@StateObject` 创建与 `.environmentObject(store)` 注入。
- `AppShellView` 的根视图结构、Tab、页面入口和可访问性行为。
- `JotJotCore` 与 `JotJotIntents` 的 public API。
- 存储路径、UserDefaults key、通知名、App Intent 定义和解析逻辑。

唯一工程接口变化：

- SwiftPM 对外暴露的 `JotJotApp` product 类型从 library 变为 executable。
- `JotJotApp` target 类型从普通 target 变为 executable target。
- `JotJotApp` SwiftUI App 类型增加 `@main` 标记，成为 executable target 的进程入口。

## 改动步骤

1. 打开 `Package.swift`。
2. 在 `products` 数组中，将 `JotJotApp` 的 product 从 `.library` 改为 `.executable`。
3. 在 `targets` 数组中，将 `JotJotApp` 的 target 从 `.target` 改为 `.executableTarget`。
4. 保持 `name: "JotJotApp"` 和 `dependencies: ["JotJotCore", "JotJotIntents"]` 不变。
5. 不修改 `JotJotCore`、`JotJotIntents`、`JotJotCoreTests` 的声明。
6. 打开 `Sources/JotJotApp/JotJotApp.swift`，将 `public struct JotJotApp: App` 修改为 `@main public struct JotJotApp: App`。
7. 执行 SwiftPM 编译验证，确认 product/target 声明语法有效。
8. 在 Xcode 中重新打开 package 或 `.swiftpm/xcode/package.xcworkspace`，等待 package resolve 完成。
9. 选择 `JotJotApp` scheme 和 iOS Simulator 目的地，点击 Run，验证是否完成构建、安装、启动。
10. 如果 Xcode 仍显示旧 scheme，执行刷新动作：关闭并重新打开 package/workspace；必要时清理 DerivedData 或 Reset Package Caches。该动作属于验证说明，不是代码变更。

## 风险点

- SwiftPM executable product 在命令行语义中通常代表可执行程序，Xcode 对 SwiftUI `App` + iOS Simulator 的识别依赖当前 Xcode/SwiftPM 工具链能力。如果当前 Xcode 仍不能生成 iOS `.app` 安装启动流程，应记录为工具链限制。
- 如果 `.executableTarget` 让 `swift build` 在 macOS host 下尝试编译包含 iOS-only API 的 App target，可能暴露平台条件问题。优先使用 Xcode iOS Simulator 构建作为本需求核心验证，`swift test` 用于 `JotJotCoreTests` 回归。
- `@main` 必须保持唯一。如果后续引入手写 Xcode App target 或其他入口文件，不能再新增第二个 `@main`，否则会出现 multiple entry point 类编译错误。
- Xcode 可能缓存旧 package scheme。程序员和测试 agent 需要区分“代码声明仍错误”和“Xcode 缓存未刷新”。
- 如果调整后出现签名、Info.plist、bundle identifier 或资源打包类错误，应记录是否直接阻塞 iOS 模拟器安装启动；只有直接阻塞运行的工程配置问题属于本需求范围。
- 如果 SwiftPM-only 被证明无法满足可运行 iOS App bundle，替代方案是新增最小 `.xcodeproj`/app target 包装现有 SwiftPM modules。但该方案超出当前最小变更，应先由架构师更新方案并由策划确认范围。

## 测试建议

### 必跑验证

1. Package 声明检查：
   - 命令：`swift package describe`
   - 期望：`JotJotApp` product 显示为 executable，target 依赖仍包含 `JotJotCore` 和 `JotJotIntents`。

2. SwiftPM 基础编译：
   - 命令：`swift build`
   - 期望：PackageDescription 语法、target 声明和 `@main` 入口无误；如受 iOS/macOS 平台差异影响失败，需记录具体错误并继续做 Xcode iOS Simulator 验证。

3. 核心测试回归：
   - 命令：`CLANG_MODULE_CACHE_PATH=.build/clang-module-cache swift test`
   - 期望：`JotJotCoreTests` 通过；该命令用于证明核心解析、存储、预算、统计逻辑未回归。

4. Xcode 运行验证：
   - 打开当前 SwiftPM package 或 `.swiftpm/xcode/package.xcworkspace`。
   - 选择 `JotJotApp` scheme。
   - 选择任一可用 iOS Simulator。
   - 点击 Run。
   - 期望：Xcode 启动模拟器，安装并启动 `JotJotApp`，进入现有 `AppShellView` 根界面。

### 缓存问题复验

如果 Xcode 没有刷新 scheme：

1. 关闭 Xcode。
2. 重新打开 package 或 `.swiftpm/xcode/package.xcworkspace`。
3. 等待 package resolve 完成。
4. 如仍不刷新，执行 Xcode 的 Reset Package Caches 或清理 DerivedData。
5. 再次选择 `JotJotApp` scheme 和 iOS Simulator 运行。

### 验证报告要求

程序员或测试 agent 的报告需要明确区分：

- SwiftPM 编译是否成功。
- Xcode 是否出现可运行 `JotJotApp` scheme。
- Xcode 是否安装并启动到 iOS 模拟器。
- App 启动后是否进入现有根界面。
- 是否存在缓存、签名、bundle 或工具链限制类阻塞。

## 回滚 / 兼容考虑

- 回滚方式：将 `Package.swift` 中 `JotJotApp` product 从 `.executable` 改回 `.library`，target 从 `.executableTarget` 改回 `.target`。
- 回滚影响：会恢复“构建成功但不能作为 iOS App scheme 运行”的原问题，因此只应在 `.executable` 路径被工具链证明不可用、且准备采用替代工程结构时回滚。
- 兼容性：本方案不修改任何持久化数据结构、文件路径、UserDefaults key、迁移逻辑、业务模型或 UI 结构，对已有本地数据无影响。
- 对外 API：如果外部 package 使用者依赖 `JotJotApp` 作为 library product，调整为 executable 会改变 package 暴露形式。当前 PRD 聚焦 App 本身运行能力，且 `JotJotApp` 是应用入口模块，不建议继续作为 library product 暴露；`JotJotCore` 和 `JotJotIntents` 仍作为可复用 library 保留。

## 替代方案记录

如推荐方案无法让 Xcode 安装并启动 iOS 模拟器，下一阶段可评估最小 Xcode 工程包装方案：

1. 新增最小 iOS App target。
2. 将 `JotJotCore` 和 `JotJotIntents` 作为 SwiftPM package dependencies 接入。
3. 保留现有 `Sources/JotJotApp/JotJotApp.swift` 的启动逻辑，必要时仅移动到 Xcode App target。
4. 不修改业务模块和 UI 行为。

该替代方案需要策划 agent 更新 PRD 或确认扩大工程范围后才能进入实施。

## 程序员 Agent 交接要求

程序员 agent 实施前需阅读：

- `docs/prd/run-ios-simulator-prd.md`
- `docs/dev/run-ios-simulator-dev-plan.md`

实施后需产出：

- `Package.swift` 实际改动说明。
- SwiftPM 声明/构建验证结果。
- Xcode iOS Simulator 运行验证结果。
- 是否触发缓存、签名、bundle 或工具链限制。
- 明确说明未修改 UI、业务逻辑、存储、解析、预算、统计和 App Intents。

测试 agent 后续应按 PRD 进行功能测试。美术 agent 后续应确认本变更无界面改动，或在 App 成功启动后验收根界面视觉未受影响。策划 agent 后续应确认运行行为满足 PRD 验收标准。
