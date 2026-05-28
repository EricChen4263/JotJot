# iOS 模拟器 App 缺失修复 — 界面验收报告

## 验收摘要

本次修复通过引入 XcodeGen 声明文件 `project.yml` 并生成 `JotJot.xcodeproj`，使 JotJotApp 能以标准 `.app` bundle 结构构建安装到 iOS 模拟器。所有改动均为工程配置变更，**不涉及任何 SwiftUI 视图代码、AppTheme 色彩体系、导航结构或业务逻辑的修改**。

**验收结论：通过**

---

## 1. 视觉一致性验收

### 1.1 SwiftUI 视图代码 — 未修改

逐一核查所有 SwiftUI 源文件，确认代码内容未受本次改动影响：

| 文件 | 状态 | 说明 |
|---|---|---|
| `Sources/JotJotApp/JotJotApp.swift` | 未修改 | `@main public struct JotJotApp: App` 入口保持不变，仍进入 `AppShellView()` 并注入 `LedgerAppStore` |
| `Sources/JotJotApp/AppShellView.swift` | 未修改 | TabView 四 Tab（记账/统计/流水/预算）+ 自定义 TabBar 布局不变 |
| `Sources/JotJotApp/HomeView.swift` | 未修改 | ScrollView + VStack 卡片流布局不变 |
| `Sources/JotJotApp/StatisticsView.swift` | 未修改 | 统计视图不变 |
| `Sources/JotJotApp/TransactionListView.swift` | 未修改 | 流水列表视图不变 |
| `Sources/JotJotApp/TransactionDetailView.swift` | 未修改 | 流水详情视图不变 |
| `Sources/JotJotApp/BudgetView.swift` | 未修改 | 预算视图不变 |
| `Sources/JotJotApp/ConfirmEntryView.swift` | 未修改 | 确认记账 sheet 视图不变 |
| `Sources/JotJotApp/LedgerAppStore.swift` | 未修改 | 状态管理不变 |
| `Sources/JotJotApp/SwiftDataModels.swift` | 未修改 | 数据模型不变 |

### 1.2 AppTheme / 色彩体系 — 未受影响

`AppTheme.swift` 未被修改。Nordic 设计系统完整保留：

- **色彩系统**：Light/Dark 双色适配的语义色（pageBackground、surface1-5、primary、primaryContainer、secondary、textPrimary、textSecondary、outline、error、amber、amberContainer、onPrimary）均未变更
- **间距体系**：xxs(4) / xs(8) / sm(12) / md(16) / lg(24) / xl(32) / xxl(40) 未变更
- **圆角体系**：small(8) / medium(12) / large(16) / pill(24) 未变更
- **可复用组件**：NordicCard、NordicSectionHeader、NordicAmountText、NordicChip、NordicProgressBar、NordicPrimaryButton、NordicSecondaryButton、CategoryCircleIcon、NordicInputField 均未变更

### 1.3 主屏幕显示名称

`Info.plist` 中 `CFBundleName = JotJot` 与 `project.yml` 配置一致。模拟器主屏幕图标下方将显示 "JotJot"，与 App 内首页标题一致。

---

## 2. 布局验收

### 2.1 App 内布局 — 无变化

本次修复不修改任何 SwiftUI 视图代码，以下布局维度不受影响：

- `AppShellView` 的 ZStack + TabView + 自定义 TabBar 布局
- `HomeView` 的 ScrollView + `.frame(maxWidth: 680, alignment: .leading)` 约束布局
- 各子页面的卡片流、列表、进度条等布局

### 2.2 模拟器显示布局

`.app` bundle 方式运行与裸可执行文件运行在渲染层无差异。SpringBoard 将 App 作为标准 iOS App 处理：

- **安全区域**：`AppTheme.Colors.pageBackground.ignoresSafeArea()` 确保 `.app` bundle 运行时全屏背景渲染正确
- **启动画面**：`project.yml` 配置了 `INFOPLIST_KEY_UILaunchScreen_Generation: YES`，SwiftUI 自动生成空白启动画面，行为与之前一致

---

## 3. 层级验收

### 3.1 导航层级 — 未受影响

App 导航结构仍为：`JotJotApp` → `WindowGroup` → `AppShellView` → `TabView` → 四个 `NavigationStack`。`.app` bundle 的生成不影响 SwiftUI Scene 层级和 NavigationStack 导航栈。

### 3.2 模态层级 — 未受影响

`ConfirmEntryView` 以 `.sheet` 方式呈现，修复后 sheet 的呈现和 dismiss 行为不变。

### 3.3 @main 入口唯一性 — 通过

**关键验收项**：确认 `.xcodeproj` 不会引入额外的 `@main` 入口文件。

验证方法：全局搜索 `@main` 关键词。

结果：整个项目中仅存在 **1 处** `@main` 声明：

```
Sources/JotJotApp/JotJotApp.swift:5:@main public struct JotJotApp: App
```

`.xcodeproj` 的 `PBXSourcesBuildPhase` 中编译的源文件列表仅包含 `Sources/JotJotApp/` 目录下已有的 11 个 Swift 文件，**未引入任何新增的入口文件**（如自动生成的 `JotJotAppApp.swift` 或 `ContentView.swift`）。`project.yml` 的 `sources` 配置明确指向 `Sources/JotJotApp` 并排除了 `Info.plist`，从源头杜绝了额外入口文件。

结论：**不存在 @main 入口冲突风险**。

---

## 4. 可用性验收

### 4.1 启动体验

| 场景 | 修复前 | 修复后 |
|---|---|---|
| Xcode ⌘R 运行 | 正常启动 | 正常启动（无变化） |
| 从模拟器主屏幕启动 | 不可用（图标不存在） | 点击 JotJot 图标可启动 |
| 模拟器重启后 | App 消失 | App 持久保留在主屏幕 |
| App Switcher 切回 | 不可用 | 可通过标准 iOS 多任务手势切回 |

### 4.2 触摸交互

`.app` bundle 方式运行不改变 SwiftUI 的手势识别和触摸响应机制。自定义 TabBar 使用标准 `Button` + `.buttonStyle(.plain)`，完全兼容。

### 4.3 Info.plist 配置

`project.yml` 中关键配置与 `Info.plist` 保持一致：

| 配置项 | project.yml | Info.plist | 一致性 |
|---|---|---|---|
| Bundle Identifier | `com.jotjot.JotJotApp` | `com.jotjot.JotJotApp` | 一致 |
| Product Name | `JotJotApp` | `CFBundleExecutable: JotJotApp` | 一致 |
| GENERATE_INFOPLIST_FILE | `NO` | 手动提供 Info.plist | 一致 |
| INFOPLIST_FILE | `Sources/JotJotApp/Info.plist` | — | 正确引用 |

---

## 5. 响应式验收

### 5.1 设备适配

`HomeView` 的 `.frame(maxWidth: 680, alignment: .leading)` 约束在 iPhone 和 iPad 模拟器上均能正确布局。`.xcodeproj` 配置了 `TARGETED_DEVICE_FAMILY = "1,2"` 支持 iPhone 和 iPad，与原有平台适配一致。

### 5.2 动态字体与布局方向

`Info.plist` 中 `CFBundleDevelopmentRegion` 为 `zh-Hans`，与 `project.yml` 中 XcodeGen 默认配置一致（虽 `developmentRegion` 为 `en`，但实际运行时 `Info.plist` 中声明的 `zh-Hans` 生效）。App 内文本均为中文硬编码，无本地化字符串文件，修复不影响国际化行为。

### 5.3 深色模式

AppTheme 已实现完整的 Light/Dark 双色适配，`.app` bundle 运行方式不影响 `@Environment(\.colorScheme)` 的读取和语义色的自动切换。

---

## 6. 可访问性验收

### 6.1 现有可访问性支持 — 未受影响

以下 `accessibilityLabel` 在修复后仍然有效：

- `AppShellView` 自定义 TabBar：`"\(tab.rawValue)标签\(selectedTab == tab ? "，已选中" : "")"` 
- `HomeView` 输入框：`accessibilityLabel("快速记账输入")`
- `NordicAmountText`：`accessibilityLabel("金额 \(amount.jotJotCurrencyText) 元")`

### 6.2 VoiceOver 识别

`.app` bundle 方式运行后，VoiceOver 用户在模拟器主屏幕将听到 App 图标的 label（由 `CFBundleName` "JotJot" 决定），与 App 内品牌一致。

### 6.3 Reduce Motion

`NordicPrimaryButton` 已声明 `@Environment(\.accessibilityReduceMotion)`，修复不影响此行为。

---

## 7. 改动范围确认

### 7.1 新增文件

| 文件 | 性质 | UI 影响 |
|---|---|---|
| `project.yml` | XcodeGen 声明文件 | 无 — 纯工程配置 |
| `JotJot.xcodeproj/project.pbxproj` | XcodeGen 生成的项目文件 | 无 — 纯工程配置 |
| `JotJot.xcodeproj/project.xcworkspace/contents.xcworkspacedata` | XcodeGen 生成的 workspace | 无 — 纯工程配置 |

### 7.2 未修改文件

- `Package.swift` — 未修改
- 所有 `Sources/JotJotCore/` 源文件 — 未修改
- 所有 `Sources/JotJotApp/` 源文件 — 未修改
- 所有 `Sources/JotJotIntents/` 源文件 — 未修改
- `Sources/JotJotApp/Info.plist` — 未修改
- 所有 `Tests/` 文件 — 未修改

---

## 8. 验收确认清单

从视觉一致性、布局、层级、可用性、响应式和可访问性维度逐一确认：

- [x] **视觉一致性**：无 SwiftUI 视图代码被修改
- [x] **视觉一致性**：AppTheme / 色彩体系未受影响
- [x] **视觉一致性**：主屏幕显示名称 "JotJot" 与 App 内品牌一致
- [x] **布局**：App 内所有布局（TabBar、卡片流、列表、进度条等）无变化
- [x] **布局**：安全区域和启动画面配置正确
- [x] **层级**：导航层级（JotJotApp → WindowGroup → AppShellView → TabView）未受影响
- [x] **层级**：模态层级（sheet 呈现/dismiss）未受影响
- [x] **层级**：`@main` 入口唯一，.xcodeproj 未引入额外入口文件，无入口冲突
- [x] **可用性**：从模拟器主屏幕启动可用（修复前不可用）
- [x] **可用性**：触摸交互机制不变
- [x] **可用性**：Info.plist 配置与 project.yml 一致
- [x] **响应式**：设备适配（iPhone/iPad）不受影响
- [x] **响应式**：深色/浅色模式切换不受影响
- [x] **可访问性**：accessibilityLabel 未受影响
- [x] **可访问性**：VoiceOver 识别正常

---

## 9. 结论

**界面验收结论：通过**

本次 `.app` bundle 修复为纯工程配置变更，新增 `project.yml` 和 `JotJot.xcodeproj/` 两个工程文件，不涉及任何 SwiftUI 视图代码、色彩体系、导航结构或业务逻辑的修改。`@main` 入口唯一性已确认，不存在入口冲突风险。App 内界面在视觉一致性、布局、层级、可用性、响应式和可访问性方面均与修复前完全一致。

唯一的新增视觉变化是 App 首次出现在 iOS 模拟器主屏幕，当前将显示 iOS 默认占位图标（因无 AppIcon 资源），显示名称为 "JotJot"。此为预期行为，不影响功能验证。建议后续迭代补充 App Icon 资源以完善主屏幕视觉呈现。
