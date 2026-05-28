# AppShellView Public Body Build Error Dev Plan

## PRD 对齐结论

已阅读 `docs/prd/build-error-appshellview-public-body-prd.md`，对 PRD 无异议。

本方案将问题限定为 `Sources/JotJotApp/AppShellView.swift` 中 `public struct AppShellView: View` 的 `body` 协议见证访问级别不足导致的编译失败。修复不得改变 Tab 结构、页面入口、图标、文案、主题、数据流或业务行为。

## 问题判断

`SwiftUI.View` 是 public protocol，`public struct AppShellView: View` 对外公开后，其满足 `View.body` 要求的 `body` 属性也必须具备 public 可见性。当前 `AppShellView.body` 未显式声明访问级别，默认为 internal，因此 Swift 编译器报错：

`Property 'body' must be declared public because it matches a requirement in public protocol 'View'`

现有 `JotJotApp` 也声明为 public，并且其 `body` 已是 `public var body: some Scene`。在 `Package.swift` 中 `JotJotApp` 作为 library product 暴露，保持 `AppShellView` public 更符合当前 target 对外公开模型。因此推荐最小修复为：仅将 `AppShellView.body` 声明为 public。

## 涉及模块

| 模块 | 文件 | 处理方式 | 说明 |
| --- | --- | --- | --- |
| JotJotApp UI Shell | `Sources/JotJotApp/AppShellView.swift` | 修改 | 将 `body` 属性访问级别提升为 public，满足 public `View` 协议要求 |
| JotJotApp 入口 | `Sources/JotJotApp/JotJotApp.swift` | 不修改 | 已通过 `AppShellView()` 创建根视图并注入 `LedgerAppStore` |
| SwiftPM 配置 | `Package.swift` | 不修改 | `JotJotApp` 当前作为 library product 暴露，非本需求范围 |
| JotJotCore / JotJotIntents | 无 | 不修改 | PRD 明确不涉及业务、存储、解析、预算、统计或 intents |

## 数据结构

本次不新增、不删除、不调整数据结构。

保持现状：

- `AppShellView.Tab`：内部枚举，仍包含 `home`、`stats`、`transactions`、`budget` 四个 case。
- `selectedTab`：仍为 `@State private var selectedTab: Tab = .home`。
- `LedgerAppStore` 注入方式不变，由 `JotJotApp` 通过 `.environmentObject(store)` 提供。

## 接口 / 组件设计

### AppShellView

维持：

- `public struct AppShellView: View`
- 默认成员初始化器仍由 Swift 合成
- `customTabBar` 仍为 private
- `Tab` 仍为内部嵌套枚举
- 所有 Tab 内容视图、SF Symbols、中文标签、accessibility label 不变

唯一接口级调整：

- `body` 从默认 internal 调整为 public，使 public `AppShellView` 对 `SwiftUI.View` 的协议实现满足 Swift 访问控制规则。

### 替代方案评估

| 方案 | 结论 | 原因 |
| --- | --- | --- |
| 将 `var body` 改为 `public var body` | 推荐 | 最小改动，直接匹配错误原因，不影响现有对外类型可见性 |
| 将 `public struct AppShellView` 改为 `struct AppShellView` | 不推荐 | 也能修复协议见证访问级别问题，但会收窄根视图类型可见性；当前 `JotJotApp` target 作为 library product 暴露，保持 public 更稳妥 |
| 调整 `Package.swift` 取消 `JotJotApp` library product | 不采用 | 扩大构建与发布模型变更范围，超出 PRD |
| 重构 AppShellView 或 TabBar | 不采用 | 与构建错误无关，违反最小修复原则 |

## 改动步骤

1. 打开 `Sources/JotJotApp/AppShellView.swift`。
2. 定位 `public struct AppShellView: View` 内的 `body` 属性。
3. 仅将该属性访问级别从默认 internal 调整为 public。
4. 不修改 `ZStack`、`TabView`、`NavigationStack`、`customTabBar`、Tab case、图标、文案、accessibility label 或环境对象注入逻辑。
5. 保存后执行构建验证。
6. 如构建继续暴露其他 public SwiftUI `View.body` 同类错误，按 PRD 边界单独记录；除非后续流程明确纳入范围，否则不要在本修复中扩展处理。

## 风险点

- 风险：提升 `body` 可见性会让 `AppShellView` 的 body 协议见证成为 public API 的一部分。
  - 判断：这是 public SwiftUI View 类型的正常要求；`body` 返回 `some View`，不会暴露具体内部视图类型。
- 风险：构建通过当前错误后，可能出现其他隐藏编译错误。
  - 判断：按 PRD 记录为后续问题，不在本次方案中扩大修复范围。
- 风险：若未来决定 `JotJotApp` 不作为 library 暴露，`AppShellView` 的 public 可见性可能不再必要。
  - 判断：这是包结构调整议题，不属于当前构建修复。

## 测试建议

### 必跑验证

1. SwiftPM 构建：
   - 命令：`swift build`
   - 期望：构建成功，不再出现 `AppShellView.body` public 访问级别错误。

2. 如本地 SwiftPM 构建遇到 clang module cache 或沙盒缓存权限问题，使用项目既有 workaround：
   - 命令：`CLANG_MODULE_CACHE_PATH=.build/clang-module-cache swift build`
   - 期望：构建成功，不再出现 `AppShellView.body` public 访问级别错误。

3. Xcode 等价验证：
   - 在 Xcode 中构建 `JotJotApp` target。
   - 期望：截图中的 `Property 'body' must be declared public because it matches a requirement in public protocol 'View'` 不再出现。

### 建议回归

1. 启动 App 后确认底部四个入口仍存在：
   - 记账：`square.and.pencil`
   - 统计：`chart.bar`
   - 流水：`list.bullet.rectangle`
   - 预算：`creditcard`

2. 点击四个 Tab，确认仍可切换到对应页面。

3. 运行已有核心测试：
   - 命令：`swift test`
   - 期望：既有测试通过；若出现与本 UI 访问级别无关的失败，单独记录。

## 回滚 / 兼容考虑

- 回滚方式：将 `AppShellView.body` 的访问级别恢复为默认 internal。
- 回滚影响：在 `AppShellView` 保持 public 的前提下会重新触发当前编译错误，因此仅应在同步将 `AppShellView` 收窄为 internal 或调整 package 暴露模型时考虑。
- 兼容性：本方案不改存储路径、UserDefaults key、数据模型、AppIntent、UI 文案或交互逻辑，对历史数据迁移和运行时行为无影响。

## 验收交接

程序员 agent 实施后需产出：

- 实际代码改动说明。
- 构建命令与结果。
- 是否发现其他 public SwiftUI `View.body` 同类错误。
- 明确说明未修改业务逻辑、Tab 结构、UI 文案和数据流。

测试 agent 应按 PRD 验证构建错误消失，并记录任何后续编译错误是否属于本需求范围外问题。

美术 agent 可按“无视觉改动”进行 UI 验收，重点确认四个 Tab 的视觉、命名、图标、布局未变化。
