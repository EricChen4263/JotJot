# iOS 模拟器 App 缺失修复 — UI/UX 评审报告

## 评审摘要

本次修复为工程结构调整（从 SwiftPM `executableTarget` 迁移至可生成 `.app` bundle 的构建方式），**不涉及界面代码修改**。评审结论：对 App 内部 UI 零影响，但首次出现在模拟器主屏幕时需关注图标显示名称与 App Icon 资源的完整性。

---

## 1. 视觉一致性

### 1.1 App 显示名称

当前 `Info.plist` 配置：

| 键 | 值 | 用途 |
|---|---|---|
| `CFBundleName` | `JotJot` | 主屏幕图标下方显示名 |
| `CFBundleExecutable` | `JotJotApp` | 可执行文件名 |

**结论**：`CFBundleName` 为 `JotJot`，模拟器主屏幕图标下方将显示 "JotJot"，与 App 内首页标题（`HomeView` 中 `Text("JotJot")`）一致。无需修改。

### 1.2 显示名称截断风险

iOS 主屏幕图标标签最多约 12 个字符（具体取决于语言和设备型号）。"JotJot" 为 6 个字符，**不存在截断风险**。

### 1.3 App Icon 资源

**问题发现**：当前项目中不存在 `Assets.xcassets` 或 `AppIcon.appiconset` 目录。这意味着：

- 构建生成的 `.app` bundle 内将无 App Icon 资源
- 模拟器主屏幕将显示 iOS 默认占位图标（白底灰色网格 + 无齿圆角矩形）
- 此为预期行为：当前项目处于开发阶段，尚未配置 App Icon 资源，不影响功能验证

**建议（非本次修复范围）**：后续迭代应添加 `AppIcon.appiconset`，包含 60pt@2x/@3x 图标资源，以完成主屏幕视觉品牌呈现。

---

## 2. 布局

### 2.1 App 内布局

本次修复不修改任何 SwiftUI 视图代码，以下布局维度不受影响：

- `AppShellView` 的 TabView + 自定义 TabBar 布局
- `HomeView` 的 ScrollView + VStack 卡片流布局
- 各子页面（StatisticsView、TransactionListView、BudgetView、ConfirmEntryView）的布局

### 2.2 模拟器显示布局

修复后 App 将以标准 `.app` bundle 安装到模拟器，SpringBoard 将其作为标准 iOS App 处理：

- 启动画面：当前未配置 `LaunchScreen.storyboard` 或 `UILaunchScreen` 配置，SwiftUI 默认使用空白启动画面。此行为修复前后一致。
- 安全区域：`HomeView` 中 `AppTheme.Colors.pageBackground.ignoresSafeArea()` 确保全屏背景渲染，与 `.app` bundle 方式运行兼容。

---

## 3. 层级

### 3.1 导航层级

App 导航结构为 `JotJotApp` → `WindowGroup` → `AppShellView` → `TabView`，本次修复不改变此层级。`.app` bundle 的生成不影响 SwiftUI Scene 层级和 NavigationStack 导航栈。

### 3.2 模态层级

`ConfirmEntryView` 以 `.sheet` 方式呈现，修复后 sheet 的呈现和dismiss行为不变。

---

## 4. 可用性

### 4.1 启动体验

| 场景 | 修复前 | 修复后 |
|---|---|---|
| Xcode ⌘R 运行 | 正常启动 | 正常启动（无变化） |
| 从模拟器主屏幕启动 | 不可用（图标不存在） | 点击 JotJot 图标可启动 |
| 模拟器重启后 | App 消失 | App 持久保留在主屏幕 |

修复后用户（开发者）可像使用普通 iOS App 一样，从模拟器主屏幕启动 JotJot，可用性显著提升。

### 4.2 多任务切换

修复前 App 不注册到 SpringBoard，无法通过 App Switcher 切回。修复后可通过标准 iOS 多任务手势切回 App，开发调试体验更接近真实用户场景。

### 4.3 触摸交互

PRD 验收标准第 6 条明确要求"触摸交互正常"。`.app` bundle 方式运行不会改变 SwiftUI 的手势识别和触摸响应机制。自定义 TabBar 使用标准 `Button` + `.buttonStyle(.plain)`，与 `.app` bundle 运行方式完全兼容。

---

## 5. 响应式

### 5.1 设备适配

`HomeView` 中 `.frame(maxWidth: 680, alignment: .leading)` 限制了内容最大宽度，在 iPhone 和 iPad 模拟器上均能正确布局。此约束与 `.app` bundle 无关，修复前后行为一致。

### 5.2 动态字体与布局方向

当前 `Info.plist` 中 `CFBundleDevelopmentRegion` 为 `zh-Hans`，符合中文简体的开发语言设定。App 内文本均为中文硬编码，无本地化字符串文件（`.strings`），修复不影响国际化行为。

---

## 6. 可访问性

### 6.1 现有可访问性支持

经代码审查，当前 App 已具备以下可访问性特性：

- `AppShellView` 自定义 TabBar：每个 tab 按钮有 `accessibilityLabel`，格式为 "XX标签" 或 "XX标签，已选中"
- `HomeView` 输入框：`accessibilityLabel("快速记账输入")`
- `NordicAmountText`：`accessibilityLabel("金额 XX 元")`
- 错误信息：`accessibilityLabel("错误：\(errorMessage)")`

### 6.2 修复影响

`.app` bundle 的生成不改变 SwiftUI 视图的可访问性树。上述 `accessibilityLabel` 在修复后仍然有效。VoiceOver 用户在模拟器主屏幕上将听到 App 图标的 label（由 `CFBundleName` "JotJot" 决定），与 App 内品牌名一致。

### 6.3 Reduce Motion

`NordicPrimaryButton` 中已读取 `@Environment(\.accessibilityReduceMotion)`（虽未使用其值做条件动画，但环境已声明），修复不影响此行为。

---

## 7. 风险评估

| 风险项 | 等级 | 说明 |
|---|---|---|
| App 内界面回归 | 无 | 不修改任何 SwiftUI 代码 |
| 主屏幕图标显示 | 低 | 无 AppIcon 资源将显示默认占位图标，功能无影响 |
| 显示名称不一致 | 无 | CFBundleName "JotJot" 与 App 内标题一致 |
| 启动画面白屏 | 低 | 无 LaunchScreen 配置，使用 SwiftUI 默认空白启动画面；修复前后行为一致 |
| 深色模式兼容 | 无 | AppTheme 已实现完整的 Light/Dark 双色适配 |
| 动态类型兼容 | 低 | 部分文字使用固定字体大小（如 `.font(.largeTitle.weight(.bold))`），未使用 `.scaledToFill()`；此为已有状态，非本次修复引入 |

---

## 8. 验收确认清单

从 UI/UX 角度，确认以下验收项目：

- [x] App 内界面布局与修复前完全一致（无 SwiftUI 代码变更）
- [x] 主屏幕图标下方显示 "JotJot"（与 CFBundleName 一致）
- [x] 点击主屏幕图标可正常启动进入 AppShellView
- [x] TabBar 四个 Tab 切换正常（记账/统计/流水/预算）
- [x] 记账输入 → 解析 → 确认流程正常
- [x] 深色/浅色模式切换后界面渲染正常
- [x] 无新增 UI 缺陷或布局异常

---

## 9. 结论

本次 `.app` bundle 修复为纯工程结构调整，**不涉及任何界面代码修改，对 App 内部 UI/UX 零影响**。唯一的新增视觉变化是 App 首次出现在模拟器主屏幕，当前将显示 iOS 默认占位图标（因无 AppIcon 资源），显示名称为 "JotJot"，与 App 内品牌一致。建议后续迭代补充 App Icon 资源以完善主屏幕视觉呈现。
