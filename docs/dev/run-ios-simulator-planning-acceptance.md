# JotJotApp iOS Simulator Run Planning Acceptance

## 验收角色

策划 agent

## 验收依据

- PRD：`docs/prd/run-ios-simulator-prd.md`
- 当前实现范围：
  - `Package.swift`：`JotJotApp` product 为 `.executable`，target 为 `.executableTarget`
  - `Sources/JotJotApp/JotJotApp.swift`：`JotJotApp` 添加唯一 `@main`

## 静态审查结果

### 目标符合性

PRD 目标是修复 Xcode/SwiftPM 中“构建成功但没有调起 iOS 模拟器”的工程配置问题，使 `JotJotApp` 具备可运行 App scheme 的基础配置。

当前实现符合该目标的静态要求：

- `Package.swift` 中 `JotJotApp` 已不再作为 library product 暴露，而是声明为 `.executable(name: "JotJotApp", targets: ["JotJotApp"])`。
- `Package.swift` 中 `JotJotApp` target 已不再是普通 `.target`，而是声明为 `.executableTarget`。
- `JotJotApp` target 仍依赖 `JotJotCore` 和 `JotJotIntents`，没有通过复制代码或绕过模块依赖解决运行问题。
- `Sources/JotJotApp/JotJotApp.swift` 已声明 `@main public struct JotJotApp: App`，具备 SwiftUI App executable target 的进程入口。
- `@main` 静态检查仅发现 1 处，符合唯一入口要求。

### 功能范围符合性

当前实现仅覆盖 PRD 指定的运行配置范围：

- 已修正 `Package.swift` 中 `JotJotApp` 的 product/target 声明。
- 已确保 `JotJotApp.swift` 中存在 SwiftUI App 启动入口。
- 保留 `AppShellView()` 作为根视图，未改变首页、Tab、导航或数据注入流程。
- 保留 `JotJotCore`、`JotJotIntents` 与 `JotJotApp` 的依赖关系。

### 不做范围符合性

静态审查未发现本次实现扩大到 PRD 不做范围：

- 未重构首页、统计页、流水页、预算页或业务 UI。
- 未修改记账解析、分类、预算、统计、存储、迁移或 App Intents 业务逻辑。
- 未新增自动记账、快捷指令、Siri、分享菜单、产品文案、弹窗、引导页、设置页或调试 UI。
- 未引入手写 `.xcodeproj`。
- 未处理 App Store 发布、证书签名、TestFlight、真机运行或生产包分发。

## 验收标准逐项判断

| PRD 验收标准 | 策划验收结论 | 说明 |
| --- | --- | --- |
| `Package.swift` 中 `JotJotApp` 不再仅作为 library product/普通 library target 暴露，而是具备可运行 App 目标配置 | 通过 | 已改为 `.executable` 和 `.executableTarget` |
| Xcode 中可以选择 `JotJotApp` 相关可运行 scheme | 需用户复验 | 当前环境未实际操作 Xcode GUI，静态配置已具备生成可运行 scheme 的基础 |
| 选择 iOS 模拟器并点击 Run 后，Xcode 能完成构建、安装并启动 `JotJotApp` | 需用户复验 | 当前环境无法确认 Xcode Run、模拟器拉起、安装和启动链路 |
| 启动后的 App 能进入现有 JotJot 根界面，不出现因类型调整导致的启动崩溃 | 需用户复验 | 静态审查确认入口仍进入 `AppShellView()`，但运行崩溃需模拟器验证 |
| `JotJotCoreTests` 仍可通过 | 需测试 agent/用户复验 | 本次策划验收未取得可用 SwiftPM 测试结果；此前程序员报告受沙盒/缓存权限阻塞 |
| 模块依赖关系保持清晰，不能复制代码或绕过依赖 | 通过 | `JotJotApp` 仍直接依赖 `JotJotCore` 和 `JotJotIntents` |
| 验证报告区分 SwiftPM 编译成功和 Xcode 安装启动成功 | 通过 | 本报告明确区分静态审查、SwiftPM 测试、Xcode Run 复验项 |

## 需要用户在 Xcode 中复验的项目

由于当前验收环境未实际调起 Xcode GUI 和 iOS Simulator，以下项目需要用户在本机 Xcode 中完成最终复验：

1. 关闭并重新打开 JotJot SwiftPM package 或 `.swiftpm/xcode/package.xcworkspace`。
2. 确认 scheme 列表中存在可运行的 `JotJotApp`。
3. 选择 iOS Simulator 作为运行目的地。
4. 点击 Run，确认 Xcode 完成构建、安装并启动 `JotJotApp`。
5. 确认 App 启动后进入现有根界面，首页、底部导航和数据注入流程无明显回归。
6. 如 Xcode 仍显示旧 scheme，按 PRD 边界情况执行 Reset Package Caches、清理 DerivedData 或重新打开 workspace 后复验。

## 需求偏移判断

未发现需求偏移。

当前实现聚焦运行配置和 App 入口，不涉及 UI、业务逻辑、数据模型、App Intents 能力、发布签名或工程结构扩大。实现内容与 PRD 目标、范围和不做范围一致。

## 策划验收结论

策划验收通过，结论限定为“基于当前可执行的静态需求审查通过”。

端到端 Xcode Run 到 iOS 模拟器的验收项仍需用户在本机 Xcode 中复验；该项属于当前环境不可直接验证的运行环境闭环，不构成需求偏移或范围扩大问题。
