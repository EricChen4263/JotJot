# AppShellView Public Body Build Error PRD

## 目标

修复 JotJot iOS 工程在 Xcode/Swift 构建时出现的 `AppShellView` 编译错误：`Property 'body' must be declared public because it matches a requirement in public protocol 'View'`，使工程恢复可构建状态。

本需求仅定义问题、范围和验收标准，不包含代码实现方案。

## 用户场景

1. 开发者在 Xcode 中构建 `JotJotApp` target 时，构建失败并在 `Sources/JotJotApp/AppShellView.swift` 报错。
2. 开发者需要继续进行 JotJot 的 iOS 功能开发、调试或 UI 验收，但当前构建错误阻塞后续工作。
3. 构建修复后，开发者应能正常编译 App，并继续验证首页、统计、流水和预算四个 Tab 的现有行为。

## 功能范围

本次修复范围仅包括构建错误对应的 Swift 访问级别问题：

- 检查 `Sources/JotJotApp/AppShellView.swift` 中 `public struct AppShellView: View` 与 `View.body` 访问级别要求是否一致。
- 采用最小改动修复编译错误，使 `AppShellView` 对 SwiftUI `View` 协议的实现满足 public 类型的协议成员可见性要求。
- 保持现有 Tab 结构、页面入口、文案、图标、主题、数据流和交互逻辑不变。
- 验证修复后 JotJot App target 可以通过 SwiftPM 或 Xcode 等价构建流程。

## 交互规则

- 本次需求不新增用户可见交互。
- 首页、统计、流水、预算四个底部 Tab 的现有切换规则保持不变。
- 修复后 App 启动入口仍由 `JotJotApp` 创建 `AppShellView()` 并注入 `LedgerAppStore`。
- 不应新增弹窗、提示、导航项、空状态或任何用户可见文案。
- 不应改变可访问性标签、视觉层级、主题色、布局间距或字体样式。

## 验收标准

- 构建不再出现 `Property 'body' must be declared public because it matches a requirement in public protocol 'View'`。
- `JotJotApp` target 可以成功编译。
- `AppShellView` 仍可作为 `JotJotApp` 的根视图被创建。
- 首页、统计、流水、预算四个 Tab 入口仍存在，且命名和 SF Symbols 图标保持现状。
- 不引入新的产品行为、UI 表现或数据迁移变化。
- 不修改与本构建错误无关的模块，例如 `JotJotCore`、`JotJotIntents`、解析逻辑、存储逻辑、预算逻辑或统计逻辑。

## 边界情况

- 如果工程中还有其他 public SwiftUI `View` 类型存在同类访问级别错误，应在构建验证阶段识别并单独记录；本需求只要求解决当前截图指向的 `AppShellView.body` 错误。
- 如果修复当前错误后暴露新的编译错误，应视为后续问题，不得在本需求中擅自扩大范围。
- 如果 `AppShellView` 的 public 可见性不是必须的，后续架构师 agent 可评估是调整类型可见性还是调整 `body` 可见性，但必须保持 `JotJotApp` 对根视图的可用性。
- 如果 Xcode 与 SwiftPM 构建结果不一致，应以能够复现用户反馈的 Xcode 构建错误为优先验收对象，同时记录 SwiftPM 构建命令结果。

## 不做范围

- 不重新设计底部 Tab、首页、统计页、流水页或预算页。
- 不调整 Nordic UI 主题、颜色、间距、字体、动效或可访问性文案。
- 不修改业务模型、记账解析、数据持久化、预算计算或统计聚合。
- 不新增测试用例要求；是否补充测试由架构师 agent 和测试 agent 根据风险判断。
- 不进行 AutoLedger/JotJot 命名迁移相关改动。
- 不回滚任何与当前构建错误无关的已有改动。

