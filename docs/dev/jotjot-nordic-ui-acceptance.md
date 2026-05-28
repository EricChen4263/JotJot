# JotJot Nordic UI 重设计 — 验收报告

| 字段 | 内容 |
|---|---|
| 版本 | 1.0 |
| 日期 | 2026-05-27 |
| 验收人 | UI/UX Designer Agent |
| 验收方式 | 代码静态审查（未运行应用） |
| 关联文档 | `docs/prd/jotjot-nordic-ui-redesign.md` `docs/dev/jotjot-nordic-ui-design-spec.md` `docs/dev/jotjot-ios-uiux.md` |
| 审查范围 | `Sources/JotJotApp/` 全部 UI 文件 |

---

## 审查文件清单

| 文件 | 行数 | 审查维度 |
|---|---|---|
| `AppTheme.swift` | 406 | 色彩系统、组件实现 |
| `AppShellView.swift` | 94 | 底部导航栏 |
| `HomeView.swift` | 175 | 色彩/布局/组件使用 |
| `StatisticsView.swift` | 350 | 色彩/布局/组件使用 |
| `TransactionListView.swift` | 299 | 色彩/布局/组件使用/Chip |
| `TransactionDetailView.swift` | 238 | 色彩/布局 |
| `BudgetView.swift` | 322 | 色彩/布局/进度条 |
| `ConfirmEntryView.swift` | 288 | 色彩/布局/Sheet |
| `JotJotApp.swift` | 15 | 入口 |

---

## 1. 视觉一致性检查

### 1.1 色彩定义验收

#### 亮色模式 — The Fjord

| Token | 规范色值 | 代码色值 | 结果 |
|---|---|---|---|
| pageBg | `#F8FAFB` | `rgb(0xF8,0xFA,0xFB)` | ✅ 通过 |
| surface1 | `#FFFFFF` | `white` | ✅ 通过 |
| surface2 | `#F2F4F5` | `rgb(0xF2,0xF4,0xF5)` | ✅ 通过 |
| surface3 | `#ECEEEF` | `rgb(0xEC,0xEE,0xEF)` | ✅ 通过 |
| surface4 | `#E6E8E9` | `rgb(0xE6,0xE8,0xE9)` | ✅ 通过 |
| surface5 | `#E1E3E4` | `rgb(0xE1,0xE3,0xE4)` | ✅ 通过 |
| primary | `#163328` | `rgb(0x16,0x33,0x28)` | ✅ 通过 |
| primaryContainer | `#163328 @ 12%` | `.opacity(0.12)` | ✅ 通过 |
| secondary | `#3B6663` | `rgb(0x3B,0x66,0x63)` | ✅ 通过 |
| tertiary | `#213130` | `rgb(0x21,0x31,0x30)` | ✅ 通过 |
| onSurface | `#191C1D` | `rgb(0x19,0x1C,0x1D)` | ✅ 通过 |
| onSurfaceVariant | `#424844` | `rgb(0x42,0x48,0x44)` | ✅ 通过 |
| outline | `#8B928E` | `rgb(0x8B,0x92,0x8E)` | ✅ 通过 |
| error | `#BA1A1A` | `rgb(0xBA,0x1A,0x1A)` | ✅ 通过 |
| amber | `#B87A2D` | `rgb(0xB8,0x7A,0x2D)` | ✅ 通过 |
| amberContainer | `#B87A2D @ 12%` | `.opacity(0.12)` | ✅ 通过 |
| onPrimary | `#FFFFFF` | `white` | ✅ 通过 |

#### 暗色模式 — Northern Night

| Token | 规范色值 | 代码色值 | 结果 |
|---|---|---|---|
| pageBg | `#121412` | `rgb(0x12,0x14,0x12)` | ✅ 通过 |
| surface1 | `#0D0F0D` | `rgb(0x0D,0x0F,0x0D)` | ✅ 通过 |
| surface2 | `#1A1C1A` | `rgb(0x1A,0x1C,0x1A)` | ✅ 通过 |
| surface3 | `#1E201E` | `rgb(0x1E,0x20,0x1E)` | ✅ 通过 |
| surface4 | `#292A28` | `rgb(0x29,0x2A,0x28)` | ✅ 通过 |
| surface5 | `#333533` | `rgb(0x33,0x35,0x33)` | ✅ 通过 |
| primary | `#A6D0BD` | `rgb(0xA6,0xD0,0xBD)` | ✅ 通过 |
| primaryContainer | `#3D6354` | `rgb(0x3D,0x63,0x54)` | ✅ 通过 |
| secondary | `#BDCBB5` | `rgb(0xBD,0xCB,0xB5)` | ✅ 通过 |
| onSurface | `#E2E3DF` | `rgb(0xE2,0xE3,0xDF)` | ✅ 通过 |
| onSurfaceVariant | `#C1C8C3` | `rgb(0xC1,0xC8,0xC3)` | ✅ 通过 |
| outline | `#8B928E` | `rgb(0x8B,0x92,0x8E)` | ✅ 通过 |
| outlineVariant | `#414844` | `rgb(0x41,0x48,0x44)` | ✅ 通过 |
| error | `#FFB4AB` | `rgb(0xFF,0xB4,0xAB)` | ✅ 通过 |
| amber | `#E6BD80` | `rgb(0xE6,0xBD,0x80)` | ✅ 通过 |
| amberContainer | `#E6BD80 @ 12%` | `.opacity(0.12)` | ✅ 通过 |
| onPrimary | `#191C1D` | `rgb(0x19,0x1C,0x1D)` | ✅ 通过 |

**结论：两套色板所有 34 个基础色值（17 亮色 + 17 暗色）与设计规范完全一致。**

### 1.2 Color(light:dark:) 扩展

`AppTheme.swift:7-15` — 扩展实现使用 `UIColor.init(dynamicProvider:)` 遍历 `traitCollection.userInterfaceStyle`，正确支持系统外观自动切换。✅ 通过

### 1.3 语义色 Token 映射

| Token | 来源 | 结果 |
|---|---|---|
| `pageBackground` | Light/Dark.pageBg | ✅ |
| `surface1` | Light/Dark.surface1 | ✅ |
| `surface2` | Light/Dark.surface2 | ✅ |
| `surface3` | Light/Dark.surface3 | ✅ |
| `surface4` | Light/Dark.surface4 | ✅ |
| `surface5` | Light/Dark.surface5 | ✅ |
| `primary` | Light/Dark.primary | ✅ |
| `primaryContainer` | Light/Dark.primaryContainer | ✅ |
| `secondary` | Light/Dark.secondary | ✅ |
| `textPrimary` | Light/Dark.onSurface | ✅ |
| `textSecondary` | Light/Dark.onSurfaceVariant | ✅ |
| `outline` | Light/Dark.outline | ✅ |
| `outlineVariant` | `Color.black.opacity(0.12)` / Dark.outlineVariant | ⚠️ 见问题 #1 |
| `error` | Light/Dark.error | ✅ |
| `amber` | Light/Dark.amber | ✅ |
| `amberContainer` | Light/Dark.amberContainer | ✅ |
| `onPrimary` | Light/Dark.onPrimary | ✅ |

**⚠️ 问题 #1 — `outlineVariant` 亮色映射不正确**

- **文件**：`AppTheme.swift:83`
- **现状**：`static let outlineVariant = Color(light: Color.black.opacity(0.12), dark: Dark.outlineVariant)`
- **规范要求**：设计规范 1.2 节明确说明亮色模式下"轮廓线次级：无此需求"。`Color.black.opacity(0.12)` 是一个近似灰色（约 `#E0E0E0`），与设计意图不符。
- **影响**：如果在亮色模式意外调用 `outlineVariant`，会显示灰色而非透明/跳过。
- **建议**：亮色映射改为 `Color.clear`，避免误用。

### 1.4 各页面颜色 Token 使用

逐文件检查了所有 `Color` / `foregroundStyle` / `fill` 调用，未发现硬编码色值。所有颜色均通过 `AppTheme.Colors.*` 引用。✅ 通过

---

## 2. 组件验收

### 2.1 NordicCard（通用卡片容器）

| 检查项 | 规范 | 代码实现 | 结果 |
|---|---|---|---|
| 背景色 | `surface1` | `AppTheme.Colors.surface1` (line 134) | ✅ |
| 默认圆角 | 12pt | `AppTheme.CornerRadius.medium` (line 122) | ✅ |
| 默认内边距 | 16pt | `AppTheme.Spacing.md` (line 123) | ✅ |
| 亮色阴影 | `y:4 blur:20 rgba(0,0,0,0.04)` | `.shadow(color: .black.opacity(0.04), radius: 20, x: 0, y: 4)` (line 143) | ✅ |
| 暗色轮廓线 | 1px `outlineVariant` | `.stroke(AppTheme.Colors.outlineVariant, lineWidth: 1)` (line 139) | ✅ |
| 暗色无阴影 | 无阴影 | `colorScheme == .dark ? .clear : ...` (line 141) | ✅ |
| 圆角 overlay 一致 | — | 与 `.cornerRadius` 使用相同值 | ✅ |

**结论：NordicCard 实现与设计规范完全一致。** ✅

### 2.2 NordicChip（分类标签）

| 检查项 | 规范 | 代码实现 (line 197-231) | 结果 |
|---|---|---|---|
| 水平内边距 | 12pt | `AppTheme.Spacing.sm` (12pt) (line 207) | ✅ |
| 垂直内边距 | 6pt | `6` (line 208) | ✅ |
| 圆角 | 8pt | `AppTheme.CornerRadius.small` (8pt) (line 219) | ✅ |
| 选中背景 | `primaryContainer` | `AppTheme.Colors.primaryContainer` (line 212) | ✅ |
| 选中文字 | `primary` | `AppTheme.Colors.primary` (line 218) | ✅ |
| 未选中背景 | `surface2` | `AppTheme.Colors.surface2` (line 214) | ✅ |
| 未选中文字 | `onSurfaceVariant` | `AppTheme.Colors.textSecondary` (line 218) | ✅ |
| 暗色未选中边框 | 1px `outline` | `.stroke(AppTheme.Colors.outline, lineWidth: colorScheme == .dark ? 1 : 0)` (line 224) | ✅ |
| 动画 | easeInOut 0.2s | `.animation(.easeInOut(duration: 0.2), value: isSelected)` (line 230) | ✅ |

**⚠️ 问题 #2 — Chip 触控区域不足 44pt**

- **文件**：`AppTheme.swift:208`
- **现状**：`HStack` 仅设置 `.padding(.vertical, 6)`，字体为 `.caption`(~12pt)，总高度约 24pt。
- **规范要求**：设计规范 B.3 节明确要求"所有可交互元素最小 44pt × 44pt"，"Chip 的最小高度 32pt + 上下内边距应确保最终触控区域 ≥ 44pt"。
- **建议**：增加 `.frame(minHeight: 44)` 或增大垂直内边距至 `(.vertical, 16)`，确保触摸区域符合 iOS HIG。

### 2.3 NordicProgressBar（进度条）

| 检查项 | 规范 | 代码实现 (line 236-272) | 结果 |
|---|---|---|---|
| 默认高度 | 8pt | `8` (line 248) | ✅ |
| 默认圆角 | 4pt | `4` (line 249) | ✅ |
| 背景色 | `surfaceMid`(=surface3) | `AppTheme.Colors.surface3` (line 259) | ✅ |
| 正常填充 (<80%) | `primary` | `AppTheme.Colors.primary` (line 244) | ⚠️ 见问题 #3 |
| 接近填充 (≥80%) | `amber` | `AppTheme.Colors.amber` (line 243) | ✅ |
| 超支填充 (>100%) | `error` | `AppTheme.Colors.error` (line 242) | ✅ |

**⚠️ 问题 #3 — 统计页进度条填充应使用 primaryContainer**

- **文件**：`AppTheme.swift:244`
- **现状**：`NordicProgressBar.fillColor` 在 ratio < 0.8 时统一返回 `primary`。
- **规范要求**：设计规范 2.4.1 节明确指出"统计页排行进度条用主色容器色（primaryContainer），非纯主色。预算页使用纯 primary 作为填充色"。
- **影响**：StatisticsView 中的分类排行进度条使用了纯 `primary` 色，与预算进度条视觉层级相同，未能形成规范要求的层级区分。
- **建议**：为 `NordicProgressBar` 增加 `fillColor` 参数，默认使用 `primaryContainer`，预算页显式传入 `primary`。
- **代码位置**：StatisticsView 使用了三次 NordicProgressBar（line 152, 217, 287），BudgetView 使用了一次（BudgetView.swift:162）。

**⚠️ 问题 #4 — 进度条入场动画曲线与规范不一致**

- **文件**：`AppTheme.swift:270`
- **现状**：`.animation(.easeInOut(duration: 0.3), value: ratio)`
- **规范要求**：设计规范 2.4.2 节要求预算进度条"easeOut 0.5s"，5.6 节要求"入场动画 width 从 0 → 目标值，easeOut 0.5s"。
- **建议**：改为 `.animation(.easeOut(duration: 0.5), value: ratio)`。

### 2.4 NordicInputField（输入框）

| 检查项 | 规范 | 代码实现 (line 370-405) | 结果 |
|---|---|---|---|
| 背景 | `surface1` | `AppTheme.Colors.surface1` (line 395) | ✅ |
| 水平内边距 | 16pt | `AppTheme.Spacing.md` (line 386) | ✅ |
| 垂直内边距 | 12pt | `AppTheme.Spacing.sm` (line 387) | ✅ |
| 暗色边框 | 1px `outlineVariant` | `outlineVariant` with `lineWidth: 1` (line 399-402) | ✅ |
| 聚焦线颜色 | `primary` | `AppTheme.Colors.primary` (line 391) | ✅ |
| 聚焦线高度 | 2pt | `2` (line 392) | ✅ |
| 聚焦动画 | easeInOut 0.25s | `.animation(.easeInOut(duration: 0.25))` (line 393) | ✅ |
| Placeholder 字体 | `.body` | 由外部传入（HomeView 中使用 `"午饭 36"`） | ✅ |

**⚠️ 问题 #5 — 输入框圆角值与组件级规范冲突**

- **文件**：`AppTheme.swift:396`
- **现状**：`.cornerRadius(AppTheme.CornerRadius.medium)` (12pt)
- **组件级规范**：设计规范 2.1.1 节要求"圆角: 8pt（小圆角）"
- **页面级规范**：PRD 4.1 节 HomeView 输入卡片要求"圆角: 12pt"
- **分析**：两份规范存在内部不一致。代码选择了页面级规范 12pt。
- **建议**：统一规范。若选择 12pt，需更新设计规范 2.1.1 中的圆角值。

**⚠️ 问题 #6 — 输入框行数限制与规范不一致**

- **文件**：`AppTheme.swift:385`
- **现状**：`.lineLimit(2...4)`
- **规范要求**：设计规范 2.1.2 节要求"最小行数 1，最大行数 3"
- **建议**：改为 `.lineLimit(1...3)`。

### 2.5 底部导航栏

| 检查项 | 规范 | 代码实现 (AppShellView.swift:53-93) | 结果 |
|---|---|---|---|
| 选中背景 | `primaryContainer` | `AppTheme.Colors.primaryContainer` (line 72) | ✅ |
| 选中文字/图标 | `primary` | `AppTheme.Colors.primary` (line 80) | ✅ |
| 未选中文字/图标 | `onSurfaceVariant` | `AppTheme.Colors.textSecondary` (line 81) | ✅ |
| 药丸圆角 | 24pt | `AppTheme.CornerRadius.pill` (line 83) | ✅ |
| 选中图标 | `.fill` 变体 | `tab.filledSystemImage` (line 61) | ✅ |
| 未选中图标 | 常规变体 | `tab.systemImage` (line 62) | ✅ |
| 选中文案 | `.caption.weight(.semibold)` | line 65 | ✅ |
| 未选中文案 | `.caption.weight(.regular)` | line 65 | ✅ |
| Tab 无阴影 | 无 | 无 `.shadow` 调用 | ✅ |
| 动画 | matchedGeometryEffect | ❌ 未实现 | ⚠️ 见问题 #7 |

**⚠️ 问题 #7 — 缺少 matchedGeometryEffect 切换动画**

- **文件**：`AppShellView.swift:53-93`
- **现状**：Tab 切换直接改变 `.background()` 状态，无动画过渡。
- **规范要求**：设计规范 2.5.5 节要求"药丸背景位移使用 `.matchedGeometryEffect(id: "tabIndicator", in: namespace)`"，"颜色切换使用 easeInOut(duration: 0.25)"。
- **建议**：添加 `@Namespace` 和 `.matchedGeometryEffect`，实现药丸滑动过渡效果。

### 2.6 NordicPrimaryButton / NordicSecondaryButton

| 检查项 | 规范 | 代码实现 | 结果 |
|---|---|---|---|
| 主按钮高度 | 44pt | `.frame(height: 44)` (line 303) | ✅ |
| 主按钮背景 | `primary` | `AppTheme.Colors.primary` (line 307) | ✅ |
| 主按钮文字 | `onPrimary` | `AppTheme.Colors.onPrimary` (line 304) | ✅ |
| 主按钮圆角 | 8pt | `AppTheme.CornerRadius.small` (line 308) | ✅ |
| 主按钮禁用 | opacity 0.4 | `.opacity(0.4)` (line 306) | ✅ |
| 次按钮高度 | 44pt | `.frame(height: 44)` (line 339) | ✅ |
| 次按钮背景 | 透明 | `.clear` (line 341) | ✅ |
| 次按钮文字 | `textPrimary` | `AppTheme.Colors.textPrimary` (line 340) | ✅ |
| 按钮缩放动画 | scale 0.97 + spring | ❌ 未实现 | ⚠️ 见问题 #8 |
| 触感反馈 | `.sensoryFeedback` | ❌ 未实现 | ⚠️ 见问题 #8 |

**⚠️ 问题 #8 — 按钮缺少缩放动画和触感反馈**

- **文件**：`AppTheme.swift:276-348`
- **现状**：`NordicPrimaryButton` 和 `NordicSecondaryButton` 均未实现按钮按下缩放动画。`@Environment(\.accessibilityReduceMotion)` 虽已声明（line 282），但字面量未被任何逻辑使用。
- **规范要求**：设计规范 2.2.3 节要求"scale 缩放至 0.97，spring(response: 0.3, dampingFraction: 0.6)" + ".sensoryFeedback(.impact(weight: .light))"，5.9 节要求"当 reduceMotion 为 true 时禁用缩放"。
- **建议**：使用 `ButtonStyle` 或 `configuration.isPressed` 实现完整交互反馈。

**⚠️ 问题 #9 — 次按钮暗色边框应使用 outlineVariant**

- **文件**：`AppTheme.swift:344-345`
- **现状**：`.stroke(AppTheme.Colors.outline, lineWidth: 1)` — 两种模式均使用 `outline`。
- **规范要求**：设计规范 1.3 节明确"次按钮边框暗色模式使用 `outlineVariant`（`#414844`）"。亮色用 `outline`（`#8B928E`），暗色用 `outlineVariant`（`#414844`）。
- **建议**：根据 `colorScheme` 条件切换边框色。

### 2.7 CategoryCircleIcon

| 检查项 | 规范 | 代码实现 (line 353-366) | 结果 |
|---|---|---|---|
| 尺寸 | 28pt | `.frame(width: 28, height: 28)` (line 359) | ✅ |
| 背景 | `primaryContainer` | `AppTheme.Colors.primaryContainer` (line 358) | ✅ |
| 图标色 | `primary` | `AppTheme.Colors.primary` (line 363) | ✅ |

**⚠️ 问题 #10 — 分类圆圈触控区域不足 44pt**

- **文件**：`AppTheme.swift:359`
- **现状**：图标圆圈 28pt × 28pt，触控区域即 28pt。
- **规范要求**：设计规范 B.3 节明确要求"图标圆圈（28pt）的触控区域应通过 `.frame(width: 44, height: 44)` 扩展"。
- **建议**：将圆形背景内容放在一个 44pt 的框架内。

### 2.8 分段控件

**⚠️ 问题 #11 — 分段控件背景使用了 surface2 而非透明**

- **文件**：`StatisticsView.swift:92`
- **现状**：`.background(AppTheme.Colors.surface2)` + `.cornerRadius(AppTheme.CornerRadius.small + 2)`
- **规范要求**：设计规范 2.7.1 节要求"容器背景：透明（不使用系统灰色底）"。
- **建议**：移除 `.background(AppTheme.Colors.surface2)` 和 `.cornerRadius`，改为透明背景。

---

## 3. 布局和间距审查

### 3.1 间距体系一致性

所有页面均使用 `AppTheme.Spacing.*` token（xxs/xs/sm/md/lg/xl/xxl），未发现硬编码间距值。✅ 通过

### 3.2 各页面间距对照

#### HomeView

| 区块间距 | 规范 | 代码 | 结果 |
|---|---|---|---|
| 标题 → 描述 | 8pt | `VStack spacing: .xs` (8pt) | ✅ |
| 描述 → 输入卡片 | 24pt | VStack spacing `.lg` (24pt) | ✅ |
| 输入卡片 → 按钮 | 16pt | VStack spacing `.lg` (24pt) | ⚠️ 见问题 #12 |
| 按钮区 → 摘要卡片 | 24pt | VStack spacing `.lg` (24pt) | ✅ |
| 摘要卡片 → 外部说明 | 24pt | VStack spacing `.lg` (24pt) | ✅ |
| 底部留白 | 32pt+ | `.padding(.bottom, .xl)` (32pt) | ✅ |
| 页面水平边距 | 24pt | `.padding(.horizontal, .lg)` (24pt) | ✅ |
| 最大宽度 | — | `.frame(maxWidth: 680)` | ✅ |

**⚠️ 问题 #12 — 输入卡片到按钮区间距为 24pt 而非 16pt**

- **文件**：`HomeView.swift:16`
- **现状**：`VStack(alignment: .leading, spacing: AppTheme.Spacing.lg)` 统一使用 24pt 间距。
- **规范要求**：设计规范 3.1 节要求"输入卡片 → 按钮区：距下 16pt"。
- **影响**：按钮与卡片之间多了 8pt 空白，视觉上略松。
- **建议**：将 VStack spacing 拆分为两个 VStack（`spacing: .lg` 用于大区块，`spacing: .md` 用于细间距），或将按钮区包裹在 `.padding(.top, -.xs)` 或独立间距处理。

#### StatisticsView

| 区块间距 | 规范 | 代码 | 结果 |
|---|---|---|---|
| 页面水平边距 | 24pt | `.padding(.horizontal, .lg)` | ✅ |
| 底部留白 | 32pt+ | `.padding(.bottom, .xl)` | ✅ |
| 最大宽度 | — | ❌ 无 `.frame(maxWidth: 680)` | ⚠️ 见问题 #13 |

#### TransactionListView

| 区块间距 | 规范 | 代码 | 结果 |
|---|---|---|---|
| 页面水平边距 | 24pt | `.padding(.horizontal, .lg)` | ✅ |
| 底部留白 | 32pt+ | `.padding(.bottom, .xl)` | ✅ |
| Chips 间距 | 8pt | `HStack spacing: .xs` (8pt) | ✅ |
| 分组标题到卡片 | 8pt | `VStack spacing: .xs` | ✅ |
| 最大宽度 | — | ❌ 无 `.frame(maxWidth: 680)` | ⚠️ 见问题 #13 |

#### BudgetView

| 区块间距 | 规范 | 代码 | 结果 |
|---|---|---|---|
| 页面水平边距 | 24pt | `.padding(.horizontal, .lg)` | ✅ |
| 卡片间距 | 16pt | `VStack spacing: .md` (16pt) | ✅ |
| 底部留白 | 32pt+ | `.padding(.bottom, .xl)` | ✅ |
| 最大宽度 | — | `.frame(maxWidth: 680)` | ✅ |

**⚠️ 问题 #13 — 部分页面缺少大屏宽度约束**

- **文件**：`StatisticsView.swift:48`, `TransactionListView.swift:77`
- **现状**：HomeView 和 BudgetView 设置了 `.frame(maxWidth: 680, alignment: .leading)`，但 StatisticsView 和 TransactionListView 没有。
- **规范要求**：PRD 7.2 节要求"Pro Max（430pt 宽）下内容宽度可读"。UX 文档要求"支持 Pro Max 大屏，内容宽度保持可读，不把列表拉得过散"。
- **建议**：为 StatisticsView 和 TransactionListView 的 ScrollView 内容也添加 `.frame(maxWidth: 680, alignment: .leading)`。

### 3.3 Chips 容器边距

**⚠️ 问题 #14 — Chips 水平边距叠加导致偏移**

- **文件**：`TransactionListView.swift:156`
- **现状**：ScrollView 内 `.padding(.horizontal, AppTheme.Spacing.xxs)` (4pt) + 外层 `.padding(.horizontal, .lg)` (24pt) = 28pt 总边距。
- **规范要求**：设计规范 3.3 节要求"容器水平边距：24pt"。
- **分析**：额外 4pt 可能是为避免第一个 Chip 阴影被裁剪，但当前 Chip 无阴影，不需要。
- **建议**：移除 ScrollView 内的额外 `.padding(.horizontal, .xxs)`，或确认是否有视觉原因保留。

---

## 4. 暗色模式审查

### 4.1 阴影/轮廓线规则

| 元素 | 亮色 | 暗色 | 代码实现 | 结果 |
|---|---|---|---|---|
| NordicCard | 阴影 | 1px 轮廓线 | `stroke(lineWidth: colorScheme == .dark ? 1 : 0)` + `shadow` 条件 `.clear` | ✅ |
| NordicInputField | 无边框 | 1px `outlineVariant` | 条件 overlay | ✅ |
| NordicChip 未选中 | 无边框 | 1px `outline` | 条件 overlay | ✅ |
| 底部导航栏 | 无阴影 | 无阴影 | 无 `.shadow` | ✅ |

### 4.2 分隔线颜色

**⚠️ 问题 #15 — 卡内分隔线在暗色模式下不可见**

- **影响文件**：多处使用 `Rectangle().fill(AppTheme.Colors.surface3)` 作为分隔线的视图
  - `StatisticsView.swift:264`
  - `TransactionDetailView.swift:75`
  - `TransactionDetailView.swift:197`
  - `ConfirmEntryView.swift:169`
  - `BudgetView.swift:82-85`
  - `BudgetView.swift:299`
  - `TransactionListView.swift:174`
- **现状**：分隔线在两种模式下均使用 `surface3`。
- **暗色模式**：`surface3` = `#1E201E`，卡片背景 `surface1` = `#0D0F0D`，两者色差仅为 `#111111` (ΔE ≈ 1.6)，近乎不可见。
- **规范要求**：设计规范 2.6.2 节明确"暗色：outlineVariant（#414844）"。
- **严重程度**：**高**
- **建议**：

```swift
// 替换所有 `Rectangle().fill(AppTheme.Colors.surface3)` 为：
@Environment(\.colorScheme) private var colorScheme
// ...
Rectangle()
    .fill(colorScheme == .dark ? AppTheme.Colors.outlineVariant : AppTheme.Colors.surface3)
    .frame(height: 1)
```

### 4.3 文字对比度

| Token | 背景色 | 文字色 | WCAG AA 估算 | 结果 |
|---|---|---|---|---|
| textPrimary | `#FFFFFF` | `#191C1D` | ~15:1 | ✅ |
| textSecondary | `#FFFFFF` | `#424844` | ~7:1 | ✅ |
| textPrimary | `#121412` | `#E2E3DF` | ~12:1 | ✅ |
| textSecondary | `#121412` | `#C1C8C3` | ~8:1 | ✅ |
| primary (button) | `#A6D0BD` | `#191C1D` | ~6:1 | ✅ |

### 4.4 预算状态色暗色可辨识性

| 状态 | 亮色 | 暗色 | 暗色对比度估算 | 结果 |
|---|---|---|---|---|
| 正常 (primary) | `#163328` | `#A6D0BD` | 与背景 `#1E201E` ≈ 7:1 | ✅ |
| 接近 (amber) | `#B87A2D` | `#E6BD80` | 与背景 ≈ 6:1 | ✅ |
| 超支 (error) | `#BA1A1A` | `#FFB4AB` | 与背景 ≈ 7:1 | ✅ |

---

## 5. 层级审查

| 检查项 | 结果 |
|---|---|
| 首页首屏快速记账入口可见（无需滚动） | ✅ 标题→输入卡片→按钮均在首屏 |
| 每个页面主焦点明确 | ✅ Home:输入框, Stats:总支出, Trans:日期分组, Budget:进度卡片 |
| 次要信息不抢占主操作 | ✅ |
| 卡片层级一致（亮色阴影/暗色轮廓线+色调） | ✅ |
| 结构化分组（日期分组、分类分组） | ✅ |

---

## 6. 可用性审查

| 检查项 | 代码位置 | 结果 |
|---|---|---|
| 金额缺失时无法保存 | `HomeView.swift:161` — `parsed.status == .needsAmount` 时显示错误 | ✅ |
| Sheet 支持半屏/全屏 | `ConfirmEntryView.swift:65` — `.presentationDetents([.medium, .large])` | ✅ |
| 搜索与 Chips 筛选叠加 | `TransactionListView.swift:18-28` — `categoryMatch && searchMatch` | ✅ |
| Swipe 编辑/删除 | `TransactionListView.swift:189-200` — `.swipeActions` | ✅ |
| 删除有销毁样式确认 | `TransactionListView.swift:191` — `Button(role: .destructive)` | ✅ |
| 金额一律使用 monospacedDigit | 多处 | ✅ |

**⚠️ 问题 #16 — HomeView 成功消息使用次要色而非主色**

- **文件**：`HomeView.swift:33`
- **现状**：`.foregroundStyle(AppTheme.Colors.textSecondary)`
- **规范要求**：PRD 4.1 节"成功消息使用主色 `.callout` 字体"。
- **建议**：改为 `AppTheme.Colors.primary`。

**⚠️ 问题 #17 — ConfirmEntryView 金额使用 textPrimary 而非 primary**

- **文件**：`ConfirmEntryView.swift:76`
- **现状**：`summaryAmountText` 的 `.foregroundStyle(AppTheme.Colors.textPrimary)`
- **规范要求**：PRD 3.2 节"顶部金额摘要使用主色文字（`.largeTitle`）"，设计规范 3.5 节也明确"使用 primary 色"。
- **建议**：改为 `AppTheme.Colors.primary`。

**⚠️ 问题 #18 — ConfirmEntryView 保存/取消在 Toolbar 而非底部卡片**

- **文件**：`ConfirmEntryView.swift:53-63`
- **现状**：取消和保存按钮分别放在 `.cancellationAction` 和 `.confirmationAction` 位置。
- **规范要求**：PRD 3.2 节"底部操作：保存（主按钮）+ 取消（次按钮）置于同一卡片内"。
- **分析**：当前实现使用标准 NavigationStack toolbar 模式，与 PRD 的底部卡片按钮布局不同。Toolbar 模式在 iOS 上也是常见的 Sheet 模式，但与 Nordic 设计方向不符。
- **建议**：将按钮从 toolbar 移到 ScrollView 底部，使用 `NordicPrimaryButton` + `NordicSecondaryButton`。

---

## 7. 响应式审查

| 检查项 | 结果 |
|---|---|
| 所有页面使用 ScrollView | ✅ |
| 页面内容使用 `.padding(.bottom, .xl)` 避免 Tab 遮挡 | ✅ |
| 金额使用 `.minimumScaleFactor(0.8)` 防止截断 | ✅ |
| 全部字体使用系统动态字体（`.largeTitle` / `.body` / `.caption` 等） | ✅ |
| StatisticsView 无大屏宽度约束 | ⚠️ 见问题 #13 |
| TransactionListView 无大屏宽度约束 | ⚠️ 见问题 #13 |
| HomeView 大屏宽度约束 680pt | ✅ |
| BudgetView 大屏宽度约束 680pt | ✅ |

---

## 8. 可访问性审查

| 检查项 | 代码位置 | 结果 |
|---|---|---|
| 金额有 VoiceOver 标签 | `AppTheme.swift:174` — `accessibilityLabel("金额 ...")` | ✅ |
| 错误消息有 VoiceOver 标签 | `HomeView.swift:27` | ✅ |
| 交易行 combined label | `TransactionListView.swift:296-297` | ✅ |
| 预算卡片 combined label | `BudgetView.swift:181-182` | ✅ |
| 确认页各字段有 accessibilityLabel | `ConfirmEntryView.swift` 多处 | ✅ |
| Tab 有 accessibilityLabel | `AppShellView.swift:87` | ✅ |
| Chip 触控区域 | `AppTheme.swift:208` — ~24pt | ❌ 见问题 #2 |
| 圆圈图标触控区域 | `AppTheme.swift:359` — 28pt | ❌ 见问题 #10 |
| 按钮触控区域 | 44pt | ✅ |
| 状态非纯颜色依赖（有文字+胶囊标签） | `BudgetView.swift:186-205` | ✅ |
| reduceMotion 支持 | 声明但未使用 | ❌ 见问题 #8 |

---

## 9. 设计规范内部矛盾

审查期间发现以下设计文档内部不一致：

| 矛盾 | 文档 A | 文档 B |
|---|---|---|
| 输入框圆角 | PRD 4.1 "圆角: 12pt" | 设计规范 2.1.1 "圆角: 8pt" |
| 分段控件背景 | PRD 4.2 "选中背景：主色容器色" | 设计规范 2.7.1 "容器背景：透明" |
| 统计进度条填充 | PRD 4.2 "填充主色" | 设计规范 2.4.1 "使用 primaryContainer" |

**建议**：统一以上矛盾点后更新相应文档。

---

## 10. 问题汇总

### 高优先级（影响视觉正确性或可访问性）

| # | 问题 | 文件:行号 | 建议 |
|---|---|---|---|
| 15 | **卡内分隔线在暗色模式下不可见** | 多处 | 改为 `colorScheme == .dark ? outlineVariant : surface3` |
| 3 | 统计页进度条应使用 primaryContainer | `AppTheme.swift:244` | 增加 `fillColor` 参数 |
| 17 | ConfirmEntryView 金额颜色应为 primary | `ConfirmEntryView.swift:76` | `textPrimary` → `primary` |
| 9 | 次按钮暗色边框应为 outlineVariant | `AppTheme.swift:345` | 条件切换边框色 |
| 16 | HomeView 成功消息应为 primary | `HomeView.swift:33` | `textSecondary` → `primary` |

### 中优先级（影响规范完整性或一致性）

| # | 问题 | 文件:行号 | 建议 |
|---|---|---|---|
| 11 | 分段控件背景使用了 surface2 | `StatisticsView.swift:92` | 改为透明 |
| 18 | ConfirmEntryView 按钮应在底部卡片而非 toolbar | `ConfirmEntryView.swift:53-63` | 使用 NordicPrimaryButton/NordicSecondaryButton |
| 7 | 缺少 Tab 切换 matchedGeometryEffect 动画 | `AppShellView.swift:53-93` | 添加 Namespace + 动画 |
| 8 | 按钮缺少缩放动画和触感反馈 | `AppTheme.swift:276-348` | 实现 scaleEffect + sensoryFeedback |
| 2 | Chip 触控区域不足 44pt | `AppTheme.swift:208` | 增加 `.frame(minHeight: 44)` |
| 10 | 分类圆圈触控区域不足 44pt | `AppTheme.swift:359` | 扩展到 44pt 框架 |
| 13 | StatisticsView/TransactionListView 缺大屏约束 | 两文件 | 添加 `.frame(maxWidth: 680)` |
| 12 | 输入卡片→按钮间距 24pt 应为 16pt | `HomeView.swift:16` | 调整间距 |
| 1 | outlineVariant 亮色映射应为 clear | `AppTheme.swift:83` | 改为 `.clear` |
| 4 | 进度条动画曲线应为 easeOut 0.5s | `AppTheme.swift:270` | 改为 `.easeOut(0.5)` |
| 14 | Chips 额外 4pt 水平边距 | `TransactionListView.swift:156` | 移除或确认必要性 |
| 5 | 输入框圆角规范内部矛盾 | `AppTheme.swift:396` | 统一规范为 8pt 或 12pt |
| 6 | 输入框行数限制 2-4 应为 1-3 | `AppTheme.swift:385` | 改为 `1...3` |

### 低优先级

| # | 问题 | 文件:行号 | 建议 |
|---|---|---|---|
| — | Tab bar 背景使用 `.regularMaterial` 而非 `.ultraThinMaterial` | `AppShellView.swift:92` | 可选改为 `.ultraThinMaterial` |
| — | 缺少独立的 NordicStatusCapsule 可复用组件 | — | 可选封装 |

---

## 11. 结论

**总体评价：基础色彩系统和组件架构质量很高，两套色板 34 个色值全部精确匹配设计规范。各页面正确使用了 AppTheme.Colors.* 语义化 Token，未发现硬编码颜色。卡片阴影/圆角/间距体系实现正确。**

**核心发现：**

1. **阻塞级问题（0 个）**：无编译或功能性问题阻断交付。
2. **高优先级问题（5 个）**：涉及暗色模式分隔线不可见、颜色 Token 错误应用、次按钮暗色边框颜色。
3. **中优先级问题（13 个）**：包括触控区域不足、Tab 动画缺失、大屏约束不统一、间距细节等。
4. **设计规范内部矛盾（3 处）**：输入框圆角、分段控件背景、统计进度条填充色在不同规范文档之间存在冲突。

**验收结果：⚠️ 有条件通过**

条件：高优先级 5 个问题必须在提测前修复。中优先级问题建议在下一个迭代中集中处理。设计规范矛盾需策划+设计同学确认后统一。

---

*验收完成日期：2026-05-27*
