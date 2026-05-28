# JotJot Nordic UI 重设计 — 补充设计规范

| 字段 | 内容 |
|---|---|
| 版本 | 1.0 |
| 日期 | 2026-05-27 |
| 关联文档 | `docs/prd/jotjot-nordic-ui-redesign.md`（主 PRD） `docs/dev/jotjot-ios-uiux.md`（现有 UI/UX） |
| 定位 | 对主 PRD 的**补充细化**，不替代 PRD，不新增功能范围 |

本文档对主 PRD 中**未充分覆盖**的 6 个维度进行深度补充：

1. 色彩应用映射（token → 具体 UI 元素）
2. 组件级设计规范（精确尺寸、状态定义）
3. 页面间距布局表（精确数值）
4. 暗色模式特殊处理
5. 过渡动画建议
6. 与现有 UI/UX 文档的差异标注

所有规范必须在 SwiftUI 中实现，使用系统 SF Symbol，兼容动态字体和 VoiceOver。

---

## 1. 色彩应用映射

### 1.1 Token 定义与 SwiftUI 实现

以下 Token 应作为 `AppTheme.Colors` 的静态计算属性，根据 `@Environment(\.colorScheme)` 自动返回对应色值。

```swift
// 示例实现模式
static var background: Color {
    @Environment(\.colorScheme) var scheme
    return scheme == .dark
        ? Color(hex: "#121412")
        : Color(hex: "#F8FAFB")
}
```

### 1.2 亮色模式映射表（The Fjord）

| UI 元素 | Token | 色值 | 说明 |
|---|---|---|---|
| **全局页面背景** | `background` | `#F8FAFB` | Safe area 外也使用此色 |
| **主要卡片背景** | `surfaceLowest` | `#FFFFFF` | 输入卡片、摘要卡片、预算卡片、交易分组卡片 |
| **次级分组背景** | `surfaceLow` | `#F2F4F5` | Chips 未选中态背景、分类详情内部分组 |
| **更深嵌套背景** | `surfaceMid` | `#ECEEEF` | 进度条底色、卡内细分隔区 |
| **更深背景** | `surfaceHigh` | `#E6E8E9` | 极少使用，预留 |
| **最深背景** | `surfaceHighest` | `#E1E3E4` | 极少使用，预留 |
| **主按钮填充** | `primary` | `#163328` | 解析按钮、保存按钮、导航选中文字 |
| **主色容器（半透明）** | `primaryContainer` | `#163328` @ 12% | 底部导航药丸、Chip 选中、进度条填充（正常态） |
| **辅色强调** | `secondary` | `#3B6663` | 分类图标、表单字段图标 |
| **三级深层色** | `tertiary` | `#213130` | 极少数需要更深强调的场景 |
| **正文/标题** | `onSurface` | `#191C1D` | 金额、标题、商户名 |
| **次要文字** | `onSurfaceVariant` | `#424844` | 标签、日期、辅助说明、来源标记 |
| **轮廓线** | `outline` | `#8B928E` | 亮色模式下不使用（PRD 明确指定） |
| **轮廓线次级** | `outlineVariant` | — | 亮色模式无此需求（见 PRD 2.1.1，"亮色模式不使用"） |
| **错误色** | `error` | `#BA1A1A` | 错误文字、超支进度条、错误 Capsule、错误输入线 |
| **琥珀警告色** | `warning` | `#B87A2D` | 预算接近 80% 进度条、警告 Capsule |
| **卡片阴影色** | `shadow` | `rgba(0,0,0,0.04)` | 仅亮色模式使用，y:4 blur:20 |
| **主按钮文字** | `onPrimary` | `#FFFFFF` | 主按钮上的白色文字 |
| **次按钮边框** | `secondaryButtonBorder` | `#8B928E` | 幽灵按钮的边框色（亮色模式借用 outline） |

### 1.3 暗色模式映射表（Northern Night）

| UI 元素 | Token | 色值 | 说明 |
|---|---|---|---|
| **全局页面背景** | `background` | `#121412` | Safe area 外也使用此色 |
| **主要卡片背景** | `surfaceLowest` | `#0D0F0D` | 输入卡片、摘要卡片、预算卡片、交易分组卡片 |
| **次级分组背景** | `surfaceLow` | `#1A1C1A` | Chips 未选中态背景、分类详情分组的次级区域 |
| **更深嵌套背景** | `surfaceMid` | `#1E201E` | 进度条底色 |
| **更深背景** | `surfaceHigh` | `#292A28` | 卡片内细分隔区 |
| **最深背景** | `surfaceHighest` | `#333533` | 极少使用，预留 |
| **主按钮填充** | `primary` | `#A6D0BD` | 解析按钮、保存按钮 |
| **主色容器** | `primaryContainer` | `#3D6354` | 底部导航药丸、Chip 选中、进度条填充（正常态） |
| **辅色强调** | `secondary` | `#BDCBB5` | 分类图标、表单字段图标 |
| **正文/标题** | `onSurface` | `#E2E3DF` | 金额、标题、商户名 |
| **次要文字** | `onSurfaceVariant` | `#C1C8C3` | 标签、日期、辅助说明、来源标记 |
| **轮廓线** | `outline` | `#8B928E` | 暗色模式卡片 1px 边框、Chip 边框 |
| **轮廓线次级** | `outlineVariant` | `#414844` | 卡内细分隔线、分隔线 |
| **错误色** | `error` | `#FFB4AB` | 错误文字、超支进度条、错误 Capsule、错误输入线 |
| **琥珀警告色** | `warning` | `#E6BD80` | 预算接近 80% 进度条、警告 Capsule |
| **卡片轮廓线** | `cardBorder` | `#414844` | 卡片边框（替代亮色阴影） |
| **主按钮文字** | `onPrimary` | `#191C1D` | 暗色模式下主按钮使用深色文字（因主色 `#A6D0BD` 较浅） |
| **次按钮边框** | `secondaryButtonBorder` | `#414844` | 幽灵按钮的边框色（暗色模式用 outlineVariant） |

### 1.4 颜色 Token 命名对照

为方便在 SwiftUI 中定义，建议使用以下命名体系（对应 Material Design 3 语义化命名规范）：

| PRD 中描述 | 本文档 Token | SwiftUI 建议命名 |
|---|---|---|
| 页面背景 | `background` | `AppTheme.Colors.background` |
| 表面一层 | `surfaceLowest` | `AppTheme.Colors.surface` |
| 表面二层 | `surfaceLow` | `AppTheme.Colors.surfaceLow` |
| 表面三层 | `surfaceMid` | `AppTheme.Colors.surfaceMid` |
| 主色 | `primary` | `AppTheme.Colors.primary` |
| 主色容器 | `primaryContainer` | `AppTheme.Colors.primaryContainer` |
| 辅色 | `secondary` | `AppTheme.Colors.secondary` |
| 文字主色 | `onSurface` | `AppTheme.Colors.onSurface` |
| 文字次要色 | `onSurfaceVariant` | `AppTheme.Colors.onSurfaceVariant` |
| 轮廓线 | `outline` | `AppTheme.Colors.outline` |
| 错误色 | `error` | `AppTheme.Colors.error` |
| 琥珀色 | `warning` | `AppTheme.Colors.warning` |

---

## 2. 组件级设计规范

### 2.1 输入框（NordicInputField）

#### 2.1.1 容器规格

| 属性 | 值 | 说明 |
|---|---|---|
| 高度 | 48pt（最小） | 保证触控区域 ≥ 44pt |
| 水平内边距 | 16pt | 左右各 16pt |
| 垂直内边距 | 12pt | 上下各 12pt |
| 圆角 | 8pt | 小圆角 |
| 背景色 | `surface`（`#FFFFFF` / `#0D0F0D`） | 与表面一层一致 |
| 暗色模式边框 | 1px `outlineVariant`（`#414844`） | 替代阴影 |

#### 2.1.2 文本输入区

| 属性 | 值 |
|---|---|
| 字体 | `.body`（SF Pro，系统动态字体） |
| 颜色 | `onSurface`（`#191C1D` / `#E2E3DF`） |
| 对齐 | 左对齐 |
| 最小行数 | 1 |
| 最大行数 | 3（允许多行输入，但限制高度） |

#### 2.1.3 Placeholder

| 属性 | 值 |
|---|---|
| 文案 | `午饭 36`（静态或轮换） |
| 字体 | `.body` |
| 颜色 | `onSurfaceVariant`，降低 opacity 至 0.5 |
| SwiftUI 实现 | `.foregroundColor(.onSurfaceVariant.opacity(0.5))` |

#### 2.1.4 聚焦态

| 属性 | 值 |
|---|---|
| 指示方式 | 输入卡片底部出现 2pt 高主色线 |
| 线条颜色 | `primary`（`#163328` / `#A6D0BD`） |
| 线条高度 | 2pt |
| 动画 | `easeInOut(duration: 0.25)` |
| 实现方式 | 通过 `@FocusState` 控制线条出现/消失，使用 `.matchedGeometryEffect` 或 `.animation(.easeInOut, value: isFocused)` |

```
┌─────────────────────────────┐
│  午饭 36                    │  ← 无聚焦：容器完整圆角
└─────────────────────────────┘

┌─────────────────────────────┐
│  午饭 36                    │  ← 聚焦中：底部 2pt 主色线
│  ██████████████████████████ │
└─────────────────────────────┘
```

#### 2.1.5 禁用/错误态

| 状态 | 视觉效果 |
|---|---|
| 禁用（输入为空） | 容器正常显示，解析按钮降低 opacity 至 0.4，不改变输入框本身 |
| 错误（解析失败） | 输入框底部 2pt 线变为 `error` 色，框体本身不变 |

### 2.2 按钮

#### 2.2.1 主按钮（NordicPrimaryButton）

| 属性 | 值 |
|---|---|
| 高度 | 44pt（最小触控区域） |
| 水平内边距 | 16pt（左右） |
| 圆角 | 8pt（小圆角） |
| 背景色 | `primary`（`#163328` / `#A6D0BD`） |
| 文字色 | `onPrimary`（`#FFFFFF` / `#191C1D`） |
| 字体 | `.body.weight(.medium)` |
| 对齐 | 文字居中 |
| 禁用态 | opacity 0.4，不拦截点击 |
| 最宽 | `fill_container`（跟随父容器） |

#### 2.2.2 次按钮（NordicSecondaryButton）

| 属性 | 值 |
|---|---|
| 高度 | 44pt（最小触控区域） |
| 水平内边距 | 16pt（左右） |
| 圆角 | 8pt（小圆角） |
| 背景色 | `Color.clear`（透明） |
| 边框 | 1px `outline`（亮色 `#8B928E`）/ `outlineVariant`（暗色 `#414844`） |
| 文字色 | `onSurface`（使用主文字色而非次要色，保证可读性） |
| 字体 | `.body.weight(.medium)` |
| 对齐 | 文字居中 |

#### 2.2.3 按钮交互反馈

| 交互 | 效果 |
|---|---|
| 按下（touch down） | scale 缩放至 0.97，duration 0.1s，spring(response: 0.3, dampingFraction: 0.6) |
| 松开（touch up） | 恢复 scale 1.0，spring 动画 |
| 触感反馈 | 使用 `UIImpactFeedbackGenerator(style: .light).impactOccurred()` |
| SwiftUI 实现 | 使用 `.scaleEffect` + `.animation(.spring(response: 0.3, dampingFraction: 0.6))` + `.sensoryFeedback(.impact(weight: .light), trigger: action)` |

```swift
// 按钮缩放动画示意
Button("解析") { action() }
    .scaleEffect(isPressed ? 0.97 : 1.0)
    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
    .sensoryFeedback(.impact(weight: .light), trigger: isActionTriggered)
```

#### 2.2.4 按钮布局规则

- 横向并列（如 `解析` + `清空`）：间距 `AppTheme.Spacing.sm`（12pt）
- 纵向并列（如 Sheet 底部操作栏）：间距 `AppTheme.Spacing.sm`（12pt）
- 主按钮在左/上，次按钮在右/下

### 2.3 分类 Chips（NordicChip）

#### 2.3.1 尺寸规格

| 属性 | 值 |
|---|---|
| 高度 | 32pt |
| 水平内边距 | 12pt |
| 垂直内边距 | 6pt |
| 圆角 | 8pt（小圆角，药丸形状由高度 + 圆角自然形成） |
| 字体 | `.caption`（系统动态字体） |

#### 2.3.2 选中态

| 属性 | 值 |
|---|---|
| 背景色 | `primaryContainer`（亮色 `#163328 @ 12%` / 暗色 `#3D6354`） |
| 文字色 | `primary`（`#163328` / `#A6D0BD`） |
| 边框 | 无 |
| 文字粗细 | `.weight(.medium)` |

#### 2.3.3 未选中态

| 属性 | 亮色 | 暗色 |
|---|---|---|
| 背景色 | `surfaceLow`（`#F2F4F5`） | `surfaceLow`（`#1A1C1A`） |
| 文字色 | `onSurfaceVariant`（`#424844`） | `onSurfaceVariant`（`#C1C8C3`） |
| 边框 | 无 | 1px `outline`（`#8B928E`） |
| 文字粗细 | `.weight(.regular)` | `.weight(.regular)` |

#### 2.3.4 Chips 容器布局

| 属性 | 值 |
|---|---|
| 滚动方向 | 水平 `ScrollView(.horizontal, showsIndicators: false)` |
| Chips 间距 | 8pt（`.xs`） |
| 容器水平边距 | 24pt（`.lg`，与页面边距一致） |
| 容器垂直边距 | 12pt（`.sm`，与列表区域上间距） |
| 初始显示 | `All` 默认选中（排在最前），`餐饮`、`交通` 跟随 |

#### 2.3.5 选中切换动画

- 选中/未选中切换：背景色和文字色使用 `easeInOut(duration: 0.2)`
- 无位移动画（避免 Chips 大小变化导致布局抖动）
- 使用 `.animation(.easeInOut(duration: 0.2), value: isSelected)`

### 2.4 进度条（NordicProgressBar）

#### 2.4.1 一般进度条（统计页分类排行）

| 属性 | 值 |
|---|---|
| 高度 | 6pt |
| 圆角 | 3pt（高度的一半） |
| 背景色 | `surfaceMid`（亮色 `#ECEEEF` / 暗色 `#1E201E`） |
| 填充色 | `primaryContainer`（`#163328 @ 12%` 亮 / `#3D6354` 暗）→ 注意：统计页排行进度条用主色容器色，非纯主色 |

**修正说明**：PRD 中提到"填充主色"，但实际应使用 `primaryContainer` 作为进度条填充色，与预算页的纯主色填充形成层级区分。预算页使用纯 `primary` 作为填充色。

#### 2.4.2 预算进度条

| 属性 | 值 |
|---|---|
| 高度 | 8pt |
| 圆角 | 4pt（高度的一半） |
| 背景色 | `surfaceMid`（亮色 `#ECEEEF` / 暗色 `#1E201E`） |
| 填充色（正常 < 80%） | `primary`（`#163328` / `#A6D0BD`） |
| 填充色（接近 ≥ 80%） | `warning`（`#B87A2D` / `#E6BD80`） |
| 填充色（超支 > 100%） | `error`（`#BA1A1A` / `#FFB4AB`） |
| 动画 | `.easeOut(duration: 0.5)` 入场填充 |

#### 2.4.3 进度条百分比标签

| 属性 | 值 |
|---|---|
| 字体 | `.body.monospacedDigit()` |
| 颜色 | 跟随进度条状态色（正常=主色，接近=琥珀，超支=错误） |
| 位置 | 进度条右侧，与进度条同行或紧贴下方 |

### 2.5 底部导航栏（NordicTabBar）

#### 2.5.1 容器规格

| 属性 | 值 |
|---|---|
| 背景色 | `background`（`#F8FAFB` / `#121412`）与页面背景一致，或使用 `.ultraThinMaterial` |
| 高度 | 约 56pt（含 safe area 约 80-90pt） |
| 阴影 | 无（亮色和暗色均不使用） |
| 暗色模式分隔 | 可选顶部 0.5pt 线，使用 `outlineVariant`（`#414844`），但 PRD 未要求 |

#### 2.5.2 选中态药丸

| 属性 | 值 |
|---|---|
| 高度 | 32pt |
| 水平内边距 | 12pt |
| 圆角 | 24pt（极大圆角，标准 pill 形状） |
| 背景色 | `primaryContainer`（亮色 `#163328 @ 12%` / 暗色 `#3D6354`） |
| Icon 颜色 | `primary`（`#163328` / `#A6D0BD`） |
| 文字颜色 | `primary`（`#163328` / `#A6D0BD`） |
| Icon 字体 | SF Symbol `.fill` 变体（例如 `house.fill`、`chart.bar.fill`、`list.bullet.rectangle.fill`、`creditcard.fill`） |
| 文字字体 | `.caption`（系统动态字体） |
| Icon 尺寸 | 约 16-18pt（SF Symbol 默认匹配 caption） |

#### 2.5.3 未选中态

| 属性 | 值 |
|---|---|
| 背景 | 透明 |
| Icon 颜色 | `onSurfaceVariant`（`#424844` / `#C1C8C3`） |
| 文字颜色 | `onSurfaceVariant`（`#424844` / `#C1C8C3`） |
| Icon 字体 | SF Symbol 常规（非 .fill）变体 |
| 文字字体 | `.caption` |

#### 2.5.4 Tab 列表与图标

| Tab | 文案 | 选中 Icon | 未选中 Icon |
|---|---|---|---|
| 记账 | `记账` | `square.and.pencil.fill` | `square.and.pencil` |
| 统计 | `统计` | `chart.bar.fill` | `chart.bar` |
| 流水 | `流水` | `list.bullet.rectangle.fill` | `list.bullet.rectangle` |
| 预算 | `预算` | `creditcard.fill` | `creditcard` |

#### 2.5.5 Tab 切换动画

- 药丸背景位移使用 `.matchedGeometryEffect(id: "tabIndicator", in: namespace)`
- 颜色切换使用 `easeInOut(duration: 0.25)`
- 禁止页面内容方向切换时出现大幅滑动动画（使用 `.opacity` 过渡或直接显示）

#### 2.5.6 布局结构示意

```
┌────────────────────────────────────────────┐
│                                            │
│  ┌──────────────┐                          │  ← 选中：药丸背景
│  │ 📝        记账│     📊       📋       💳 │
│  └──────────────┘                          │  ← 未选中：仅 icon + 文字
│                                            │
└────────────────────────────────────────────┘
```

### 2.6 卡片容器（NordicCard）

#### 2.6.1 通用卡片样式

| 属性 | 值 |
|---|---|
| 背景色 | `surface`（= PRD 表面一层 `#FFFFFF` / `#0D0F0D`） |
| 圆角 | `CornerRadius.medium`（12pt）或 `CornerRadius.large`（16pt，摘要/统计卡片） |
| 内边距 | `Spacing.md`（16pt） |
| 亮色阴影 | `y: 4, blur: 20, color: rgba(0,0,0,0.04)` |
| 暗色边框 | 1px `outlineVariant`（`#414844`），无阴影 |

#### 2.6.2 卡片内分组线

| 属性 | 值 |
|---|---|
| 方向 | 水平 1px 线，从卡片左内边距到右内边距 |
| 颜色 | 亮色：`surfaceMid`（`#ECEEEF`） 暗色：`outlineVariant`（`#414844`） |
| 上下留白 | 线条上下各 `Spacing.xxs`（4pt） |
| 使用场景 | 交易列表分组内行之间、确认页字段之间 |

#### 2.6.3 卡片变体

| 变体 | 圆角 | 典型用途 |
|---|---|---|
| `NordicCard.standard` | 12pt | 输入容器、普通信息卡片 |
| `NordicCard.summary` | 16pt | 本月摘要、总支出、预算总览 |
| `NordicCard.list` | 12pt | 交易分组卡片 |
| `NordicCard.detail` | 16pt | 分类详情、交易详情 |

### 2.7 分段控件（NordicSegmentedControl）

#### 2.7.1 规格

| 属性 | 值 |
|---|---|
| 整体高度 | 36pt |
| 段内边距 | 水平 16pt，垂直 8pt |
| 段间距 | 4pt（段与段之间的空隙） |
| 圆角 | 8pt（选中背景） |
| 容器背景 | 透明（不使用系统灰色底） |
| 选中背景 | `primaryContainer`（`#163328 @ 12%` 亮 / `#3D6354` 暗） |
| 选中文字色 | `primary` |
| 未选中文字色 | `onSurfaceVariant` |
| 字体 | `.subheadline.weight(.medium)` |
| 动画 | 选中背景使用 `.matchedGeometryEffect` 平滑滑动 |

### 2.8 分类图标圆圈（NordicCategoryIcon）

#### 2.8.1 规格（交易列表每行左侧图标）

| 属性 | 值 |
|---|---|
| 圆圈尺寸 | 28pt × 28pt |
| 圆角 | 14pt（圆形） |
| 背景色 | `primaryContainer`（`#163328 @ 12%` 亮 / `#3D6354` 暗） |
| Icon 颜色 | `primary`（`#163328` / `#A6D0BD`） |
| Icon 尺寸 | SF Symbol，约 14pt（imageScale: .medium） |
| Icon | 按分类映射 SF Symbol（见 2.8.3） |

#### 2.8.2 分类 Icon 映射

| 分类 | SF Symbol |
|---|---|
| 餐饮 | `fork.knife` |
| 交通 | `car.fill` |
| 购物 | `bag.fill` |
| 娱乐 | `gamecontroller.fill` |
| 居住 | `house.fill` |
| 通讯 | `phone.fill` |
| 医疗 | `cross.case.fill` |
| 教育 | `book.fill` |
| 其他 | `ellipsis.circle.fill` |

### 2.9 状态胶囊标签（NordicStatusCapsule）

#### 2.9.1 规格

| 属性 | 值 |
|---|---|
| 高度 | 24pt |
| 水平内边距 | 10pt |
| 圆角 | 12pt（pill） |
| 字体 | `.caption.weight(.medium)` |

#### 2.9.2 变体

| 状态 | 背景色 | 文字色 | 文案示例 |
|---|---|---|---|
| 建议确认 | `warning` @ 12% opacity | `warning` | `建议确认` |
| 接近预算（≥ 80%） | `warning` @ 12% opacity | `warning` | `接近预算` |
| 超支（> 100%） | `error` @ 12% opacity | `error` | `已超出` |
| 正常/成功 | `primaryContainer`（即 primary @ 12%） | `primary` | `已保存`（toast 场景） |

---

## 3. 页面间距布局表

以下所有间距单位为 pt。标记 `-` 表示该处无独立间距（元素紧密相邻）。

### 3.1 记账 Tab（HomeView）

| 区块 | 距上 | 距下 | 水平边距 | 备注 |
|---|---|---|---|---|
| Safe area top → 标题 `JotJot` | 0 | — | — | 标题在 NavigationStack toolbar 或顶部 |
| 标题 → 描述文案 | 8 | — | 24 | `.largeTitle` 与 `.subheadline` 间距 |
| 描述文案 → 输入卡片 | 24 | — | 24 | 主要间距 |
| 输入卡片内边距 | — | — | 16 | 卡片内部 |
| 输入文字上下内边距 | 12 | 12 | 16 | 确保总高度 ≥ 48pt |
| 输入卡片 → 按钮区 | 16 | — | 24 | 卡片与按钮 |
| 解析按钮 ↔ 清空按钮 | — | — | 12（按钮间距） | 两个按钮之间 |
| 按钮区 → 错误/成功消息 | 8 | — | 24 | 消息行 |
| 消息 → 摘要卡片 | 24 | — | — | |
| 摘要卡片内边距 | — | — | 16 | |
| 摘要卡片标题 → 总支出 | 4 | — | — | |
| 总支出 → 分类列表 | 12 | — | — | |
| 分类行之间 | 8 | — | — | 每行间隔 |
| 摘要卡片 → 外部说明 | 24 | — | — | |
| 外部说明 → Safe area bottom | — | 32+ | — | 避免 Tab 遮挡 |

### 3.2 统计 Tab（StatisticsView）

| 区块 | 距上 | 距下 | 水平边距 | 备注 |
|---|---|---|---|---|
| Safe area top → 分段控件 | 0 | — | 24 | 顶部第一块 |
| 分段控件 → 总支出区域 | 24 | — | 24 | |
| 标题 `本月总支出` → 金额数字 | 4 | — | 24 | `.subheadline` → `.largeTitle` |
| 金额 → 对比文字 | 4 | — | 24 | `+8%` 行 |
| 对比文字 → 分类排行卡片 | 24 | — | 24 | |
| 排行卡片标题 → 第一行 | 12 | — | — | 卡片内 |
| 分类排行行之间 | 0 | — | — | 行直接紧贴，各行内部含进度条 |
| 每行内：icon+名称 + 金额 | — | — | — | HStack 内部 |
| 每行内：进度条 | 上方 4 | 下方 4 | — | 与行内文字间距 |
| 排行卡片 → 分类详情卡片 | 24 | — | 24 | 仅在选中分类时出现 |
| 详情卡片内边距 | — | — | 16 | |
| 分类详情卡片 → 底部 | — | 32+ | — | |

### 3.3 流水 Tab（TransactionListView）

| 区块 | 距上 | 距下 | 水平边距 | 备注 |
|---|---|---|---|---|
| Safe area top → 搜索栏 | 0 | — | — | `.searchable` 由系统处理 |
| 搜索栏 → 月份选择器 | 12 | — | 24 | |
| 月份选择器 → 分类 Chips | 12 | — | 24 | |
| Chips 容器高度 | — | — | — | 约 44pt（含内边距） |
| Chips → 交易列表 | 16 | — | — | |
| 日期分组标题 → 卡片 | 8 | — | 24 | 分组标题在卡片外 |
| 卡片内边距 | — | — | 16 | |
| 卡片内交易行之间 | — | — | — | 分隔线 + 上下 4pt |
| 每行内：圆圈图标 + 信息 | — | — | — | HStack，图标与文字间距 12pt |
| 交易行内：商户名 → 来源标签 | 2 | — | — | |
| 分组卡片之间 | 16 | — | 24 | |
| 最后卡片 → 底部 | — | 32+ | — | |

### 3.4 预算 Tab（BudgetView）

| 区块 | 距上 | 距下 | 水平边距 | 备注 |
|---|---|---|---|---|
| Safe area top → 总预算卡片 | 0 | — | 24 | 页面顶部 |
| 总预算卡片内边距 | — | — | 16 | |
| 卡片标题 → 数字行 | 4 | — | — | |
| 数字行 → 进度条 | 12 | — | — | |
| 进度条 → 状态行 | 8 | — | — | |
| 总预算卡片 → 分类预算卡片 | 16 | — | 24 | |
| 分类预算卡片内边距 | — | — | 16 | |
| 分类预算卡片之间 | 16 | — | 24 | |
| 最后一预算卡片 → 创建入口 | 24 | — | 24 | |
| 创建入口卡片内边距 | — | — | 16 | |
| 创建入口行之间 | — | — | — | 分隔线 + 上下 4pt |
| 创建入口 → 底部 | — | 32+ | — | |

### 3.5 Sheet 页面（ConfirmEntryView / TransactionEditorView / BudgetEditorView）

| 区块 | 距上 | 距下 | 水平边距 | 备注 |
|---|---|---|---|---|
| Sheet 顶部 → 抓取手柄 | 0 | — | — | 系统自动 |
| 手柄 → 标题/摘要 | 20 | — | 24 | |
| 金额摘要（确认页） | — | — | 24 | `.largeTitle`，使用 `primary` 色 |
| 金额 → 字段卡片 | 24 | — | 24 | |
| 字段卡片内边距 | — | — | 16 | |
| 字段行之间 | — | — | — | 分隔线 + 上下 8pt |
| 每行内：标签 + 值 | — | — | — | HStack，标签与值间距 ≥ 16pt |
| 字段卡片 → 建议确认标签 | 12 | — | 24 | 仅在低置信字段时出现 |
| 标签 → 原始文本折叠区 | 16 | — | 24 | DisclosureGroup |
| 折叠区 → 底部操作栏 | 32 | — | 24 | 固定底部 |
| 底部操作栏：保存 + 取消 | — | — | — | 间距 12pt |
| 操作栏 → Sheet 底部 | — | 24+ | — | |

### 3.6 间距速查卡片（开发用）

```
┌─────────────────────────────────────────┐
│  AppTheme.Spacing 速查                   │
│                                         │
│  xxs = 4pt   图标与文字紧贴、卡内微间距  │
│  xs  = 8pt   文字行间距、Chip 间、Chip 内│
│  sm  = 12pt  按钮间距、卡片内分组、输入框│
│  md  = 16pt  卡片内边距、标准 section 间距│
│  lg  = 24pt  页面水平边距、卡片之间      │
│  xl  = 32pt  大 section 间距、底部留白   │
│  xxl = 40pt  页面顶部留白（备用）        │
└─────────────────────────────────────────┘
```

---

## 4. 暗色模式特殊处理

### 4.1 全局策略

| 处理项 | 策略 | 实现方式 |
|---|---|---|
| 颜色切换 | 所有颜色通过 `@Environment(\.colorScheme)` 自动切换 | `AppTheme.Colors` 内部判断 `colorScheme` 返回对应色值 |
| 阴影替换 | 亮色用 `.shadow()`，暗色用 `.overlay(RoundedRectangle().stroke())` | 条件判断 `colorScheme == .dark` |
| 对比度保证 | 文字与背景对比度 ≥ 4.5:1（WCAG AA） | 使用 PRD 指定色值已验证对比度 |
| 切换不丢状态 | `@State` 和 `@StateObject` 保持不变 | 避免在 `colorScheme` 变化时重建视图 |

### 4.2 需要特别处理的元素

| 元素 | 亮色 | 暗色 | 注意事项 |
|---|---|---|---|
| **卡片** | 白色背景 + 极柔阴影 | 近黑面 + 1px 轮廓线 | 不能只换背景色不换边框 |
| **Chip 未选中** | 表面二层背景，无边框 | 表面二层背景 + 1px 轮廓线 | 暗色无边框无法与背景区分 |
| **分隔线（卡内）** | 亮色用 `surfaceMid` | 暗色用 `outlineVariant` | 不能用同一条颜色 |
| **主按钮** | 深色填充 + 白色文字 | 浅色填充 + 深色文字 | 按钮文字色必须倒置 |
| **次按钮边框** | 使用 `outline`（`#8B928E`） | 使用 `outlineVariant`（`#414844`） | 暗色边框应更暗 |
| **预算接近/超支** | 背景用琥珀/红色低透明 | 同样使用低透明背景 | 暗色下饱和度需降低（已由 PRD 色值保证） |
| **进度条底色** | `surfaceMid`（`#ECEEEF`） | `surfaceMid`（`#1E201E`） | 色值不同 |
| **输入框 placeholder** | opacity 0.5，`onSurfaceVariant` | opacity 0.5，`onSurfaceVariant` | 暗色下可以微调 opacity 至 0.45 |
| **分类圆圈图标** | 主色容器背景 | 主色容器背景（色值不同） | 自动切换 |
| **空状态文字** | `onSurfaceVariant` | `onSurfaceVariant` | 无需特殊处理 |

### 4.3 暗色模式实现检查清单

- [ ] 所有 `Color` 初始化使用 `AppTheme.Colors.*` 而非硬编码
- [ ] 所有卡片在暗色模式显示轮廓线，亮色模式显示阴影
- [ ] 主按钮文字在两种模式下对比度 ≥ 4.5:1
- [ ] Chips 未选中态在暗色模式有可见边框
- [ ] 分隔线、进度条底色在两种模式下都能区分
- [ ] SF Symbol 图标在暗色下有足够对比度
- [ ] 预算进度条状态色（正常/接近/超支）在暗色下可辨识
- [ ] 分类圆圈图标内 SF Symbol 在暗色下可见
- [ ] `.matchedGeometryEffect` 等动画 ID 不因 colorScheme 变化失效

---

## 5. 过渡动画建议

### 5.1 设计原则

- 使用系统动画，不引入 Lottie 或自定义关键帧
- 动画时长控制在 0.15–0.35s，避免拖沓
- 使用 `spring` 用于需要物理感的交互（按钮、sheet），使用 `easeInOut` 用于颜色/透明度过渡
- 动画必须可通过 `UIAccessibility.isReduceMotionEnabled` 减弱

### 5.2 Tab 切换

| 属性 | 值 | SwiftUI 实现 |
|---|---|---|
| 药丸位移 | Spring(duration: 0.35, bounce: 0.15) | `.matchedGeometryEffect` + `.animation(.spring(response: 0.35, dampingFraction: 0.7))` |
| 颜色过渡 | 0.2s easeInOut | `.animation(.easeInOut(duration: 0.2), value: isSelected)` |
| 页面内容 | 0.15s opacity crossfade | 在 TabView 外层加 `.transition(.opacity)` |

**注意**：不使用页面滑动切换（`.slide`）。Tab 切换应始终是瞬间内容替换 + 轻微 opacity 过渡，避免用户感知"页面在滑动"。

### 5.3 Sheet 弹出

| 属性 | 值 | 实现 |
|---|---|---|
| 弹出方式 | 系统 sheet（`.sheet` modifier） | 系统默认动画（从底部滑入） |
| 半屏/全屏拖拽 | `.presentationDetents([.medium, .large])` | 系统手势 |
| 内部内容过渡 | 随系统 sheet 动画自然出现 | 不额外叠加动画 |

**注意**：Sheet 内的输入框应在 Sheet 完全展示后自动聚焦（使用 `.onAppear` + 延迟 0.3s 聚焦），避免聚焦动画与 Sheet 入场动画冲突。

### 5.4 按钮按下缩放

```swift
// 推荐实现方式
struct NordicButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
```

| 属性 | 值 |
|---|---|
| 缩放比例 | 0.97 |
| 动画曲线 | Spring(response: 0.3, dampingFraction: 0.6) |
| 触感反馈 | `.sensoryFeedback(.impact(weight: .light))` |

### 5.5 聚焦态输入线

| 属性 | 值 |
|---|---|
| 出现 | scaleX 从 0 → 1，duration 0.25s，easeOut |
| 消失 | opacity 1 → 0，duration 0.15s，easeIn |
| 颜色切换（正常→错误） | easeInOut 0.2s |

### 5.6 进度条填充

| 属性 | 值 |
|---|---|
| 入场动画 | width 从 0 → 目标值，easeOut 0.5s |
| 数值变化 | width 插值动画，spring 0.4s |
| 颜色切换 | easeInOut 0.25s（状态从正常→接近/超支） |

### 5.7 Chip 选中切换

| 属性 | 值 |
|---|---|
| 背景色过渡 | easeInOut 0.2s |
| 文字色过渡 | easeInOut 0.2s |
| 无 layout 动画 | 使用 `.drawingGroup()` 避免 layout 抖动 |

### 5.8 列表项出现（流水页、统计页）

| 属性 | 值 |
|---|---|
| 初始加载 | 可选的列表项淡入（stagger 0.05s per item） |
| MVVM 数据刷新 | 不使用动画，直接显示 |
| 删除项 | 系统 swipe action 动画 |

### 5.9 无障碍减弱动画

```swift
@Environment(\.accessibilityReduceMotion) var reduceMotion

// 当 reduceMotion 为 true 时，禁用缩放和弹性动画
.animation(reduceMotion ? nil : .spring(), value: someValue)
```

---

## 6. 与现有 UI/UX 文档的差异标注

### 6.1 设计方向：从"概念建议"到"精确规范"

| 维度 | 现有文档（jotjot-ios-uiux.md） | 本次 PRD（jotjot-nordic-ui-redesign.md） | 变更性质 |
|---|---|---|---|
| 色彩 | "近白/雾灰"、"冷杉绿"等描述性语言 | 精确 hex 色值，亮暗两套完整色板 | **精确化** |
| 间距 | 无明确数值 | 8px 基础节奏 + 7 档具体间距 | **新增** |
| 圆角 | "iOS 原生感范围内" | 4 档精确数值（8/12/16/24pt） | **新增** |
| 阴影 | "不厚重阴影" | 精确参数：y:4 blur:20 rgba(0,0,0,0.04) | **精确化** |
| 底部导航 | 无具体样式 | 填充药丸 + 精确尺寸 | **新增** |
| Chips | 概念提及 | 精确样式 + 选中/未选中态 | **新增** |
| 进度条 | 概念提及 | 精确高度 + 状态色逻辑 | **新增** |
| 输入框 | "轻薄圆角容器" | 精确样式 + 聚焦态规格 | **精确化** |
| 按钮 | "系统 tint" | 主按钮/次按钮精确规格 | **精确化** |

### 6.2 设计系统：从"隐式约定"到"显式系统"

| 现有文档 | 本次 PRD | 性质 |
|---|---|---|
| 没有明确的设计系统概念 | `AppTheme` 枚举体系，含 Spacing / CornerRadius / Colors / ProgressBar | **结构性新增** |
| 组件随页面描述附带 | 全局组件规范独立成章 | **架构性新增** |
| 无实施顺序 | 四阶段实施建议 | **工程化新增** |

### 6.3 视觉方向：保持一致，但更具体

| 现有文档 | 本次 PRD |
|---|---|
| 极简、Nordic、克制、iOS 原生感 | 保持一致 |
| "自然色：近白、雾灰、石墨黑、冷杉绿、冰蓝、苔藓绿" | 精确为"The Fjord"色板（7 个表面渐变 + 主色/辅色/三级色） |
| "主操作：低饱和冷杉绿或系统蓝的克制版本" | 确定主色为 `#163328`（冷杉深绿），不再保留蓝色选项 |
| "预算接近 80%：低饱和琥珀色" | 确定琥珀色为 `#B87A2D` |
| "超支：低饱和红" | 确定错误色为 `#BA1A1A` |

### 6.4 与现有 UI/UX 文档第 13 节验收标准的对齐

| 现有验收标准 | PRD 补充情况 | 本文档补充情况 |
|---|---|---|
| 视觉一致性 | PRD 细化到精确色值 | 本文档细化到 token 映射 |
| 布局 | PRD 给出每页面布局图 | 本文档给出精确间距表 |
| 层级 | PRD 覆盖 | — |
| 可用性 | PRD 功能等价范围明确 | — |
| 响应式 | PRD 第 7 节验收覆盖 | — |
| 可访问性 | PRD 第 7.5 节覆盖 | — |

### 6.5 现有文档第 14 节待确认问题进展

| 原始待确认问题 | 本次 PRD 状态 |
|---|---|
| 快捷指令默认行为 | 未变更（仍待确认） |
| 产品命名（AutoLedger → JotJot） | 确认使用 JotJot |
| 分类是否允许自定义 | 未变更 |
| 原始文本保存策略 | 未变更 |
| 收入/退款/转账范围 | PRD 明确不做（第 5 条） |
| 重复入账检测 | 未变更 |

---

## 附录 A：SF Symbol 参考汇总

| 位置 | 分类/功能 | Symbol（未选中） | Symbol（选中/.fill） |
|---|---|---|---|
| Tab 1 | 记账 | `square.and.pencil` | `square.and.pencil.fill` |
| Tab 2 | 统计 | `chart.bar` | `chart.bar.fill` |
| Tab 3 | 流水 | `list.bullet.rectangle` | `list.bullet.rectangle.fill` |
| Tab 4 | 预算 | `creditcard` | `creditcard.fill` |
| 搜索 | — | `magnifyingglass` | — |
| 月份 ← | — | `chevron.left` | — |
| 月份 → | — | `chevron.right` | — |
| 分类图标 | 餐饮 | `fork.knife` | `fork.knife` |
| 分类图标 | 交通 | `car` | `car.fill` |
| 分类图标 | 购物 | `bag` | `bag.fill` |
| 分类图标 | 娱乐 | `gamecontroller` | `gamecontroller.fill` |
| 分类图标 | 居住 | `house` | `house.fill` |
| 分类图标 | 通讯 | `phone` | `phone.fill` |
| 分类图标 | 医疗 | `cross.case` | `cross.case.fill` |
| 分类图标 | 教育 | `book` | `book.fill` |
| 分类图标 | 其他 | `ellipsis.circle` | `ellipsis.circle.fill` |
| 操作 | 删除 | `trash` | — |
| 操作 | 编辑 | `pencil` | — |
| 操作 | 清空/关闭 | `xmark` | — |
| 操作 | 创建预算 | `gauge` | — |
| 操作 | 分类预算 | `square.grid.2x2` | — |
| 状态 | 已保存 | `checkmark.circle` | `checkmark.circle.fill` |
| 状态 | 错误 | `exclamationmark.triangle` | `exclamationmark.triangle.fill` |
| 状态 | 选中标记 | `checkmark` | — |

---

## 附录 B：SwiftUI 动态字体与 VoiceOver 兼容

### B.1 动态字体策略

- 所有字体使用系统语义字体（`.largeTitle`、`.title`、`.body` 等），不使用固定 pt 值
- 唯一例外：`.monospacedDigit()` 修饰符，它不影响动态字体缩放
- 关键区域（金额数字、进度条标签）在大字体下使用 `minimumScaleFactor(0.5)` 作为安全网

### B.2 VoiceOver 实现指南

- 为每个关键视图添加 `.accessibilityLabel()` 和 `.accessibilityHint()`
- 预算进度条使用 `.accessibilityValue("已用 ¥3,200，共 ¥5,000，使用率 64%")`
- 交易列表行使用组合标签：
  ```swift
  .accessibilityElement(children: .combine)
  .accessibilityLabel("星巴克，餐饮，支出 ¥32.00，今天，来源手动输入")
  ```
- 状态 Capsule 使用 `.accessibilityLabel("接近预算")` 或 `.accessibilityLabel("已超出")`

### B.3 触控区域

- 所有可交互元素最小 44pt × 44pt
- Chip 的最小高度 32pt + 上下内边距应确保最终触控区域 ≥ 44pt
- 图标圆圈（28pt）的触控区域应通过 `.frame(width: 44, height: 44)` 扩展

---

*本文档结束。与主 PRD（`jotjot-nordic-ui-redesign.md`）配合使用。本文档新增内容优先作为设计实施参考。*
