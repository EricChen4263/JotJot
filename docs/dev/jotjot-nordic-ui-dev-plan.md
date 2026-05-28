# JotJot Nordic UI 重设计 — 代码实施方案

| 字段 | 内容 |
|---|---|
| 版本 | 1.0 |
| 日期 | 2026-05-27 |
| 状态 | 待实施 |
| 关联 PRD | `docs/prd/jotjot-nordic-ui-redesign.md` |
| 关联 UI/UX 文档 | `docs/dev/jotjot-ios-uiux.md` |

---

## 1. 涉及模块与文件清单

| 文件 | 路径 | 改动程度 | 说明 |
|---|---|---|---|
| `AppTheme.swift` | `Sources/JotJotApp/AppTheme.swift` | **重写** | 建立完整 Nordic 设计系统，替换全部现有内容 |
| `JotJotApp.swift` | `Sources/JotJotApp/JotJotApp.swift` | **小幅修改** | 移除 `.tint(AppTheme.tint)`，改为新 Theme 入口 |
| `AppShellView.swift` | `Sources/JotJotApp/AppShellView.swift` | **大量修改** | 自定义底部导航栏（药丸选中态） |
| `HomeView.swift` | `Sources/JotJotApp/HomeView.swift` | **重写** | 卡片式布局，Nordic 输入卡片，聚焦状态线 |
| `StatisticsView.swift` | `Sources/JotJotApp/StatisticsView.swift` | **重写** | 自定义分段控件，卡片式分类排行，进度条改造 |
| `TransactionListView.swift` | `Sources/JotJotApp/TransactionListView.swift` | **重写** | Chips 筛选，按日期分组卡片列表 |
| `TransactionDetailView.swift` | `Sources/JotJotApp/TransactionDetailView.swift` | **大量修改** | 卡片式详情布局，TransactionEditorView 卡片化 |
| `BudgetView.swift` | `Sources/JotJotApp/BudgetView.swift` | **重写** | 独立预算卡片，厚进度条，状态色切换 |
| `ConfirmEntryView.swift` | `Sources/JotJotApp/ConfirmEntryView.swift` | **重写** | 卡片式布局，presentationDetents，DisclosureGroup 折叠 |

**不改动的文件：**

| 文件 | 说明 |
|---|---|
| `LedgerAppStore.swift` | 数据层核心，保持不动 |
| `SwiftDataModels.swift` | 模型定义，保持不动 |
| `JotJotCore/*` | 核心逻辑模块，保持不动 |
| `JotJotIntents/*` | 快捷指令模块，保持不动 |

---

## 2. AppTheme 改造方案

### 2.1 整体架构

`AppTheme` 从 Enum 改为顶层命名空间，内部嵌套多个子命名空间组织色彩、间距、圆角、阴影、组件。

```swift
// AppTheme.swift — 整体结构
enum AppTheme {
    // ① 色彩系统（Color extension）
    // ② 间距常量
    // ③ 圆角常量
    // ④ 阴影工具
    // ⑤ 可复用视图组件
}
```

### 2.2 色彩系统设计

#### 2.2.1 实现方案：`Color(light:dark:)` 便利初始化

使用 `@Environment(\.colorScheme)` + `Color` 自定义扩展，而不是在每个 View 中判断 `colorScheme`。推荐用一个 `Color` 便利构造器：

```swift
import SwiftUI

extension Color {
    /// 自动适配浅色/暗色模式的便利构造器
    init(light: Color, dark: Color) {
        #if os(iOS)
        self.init(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
        #else
        // macOS 兼容（本项目暂不需要，保留占位）
        self.init(light)
        #endif
    }
}
```

#### 2.2.2 完整色板定义

在 `AppTheme` 下定义 `Colors` 枚举保存全部色板：

```swift
enum AppTheme {
    /// Nordic 设计系统色彩
    enum Colors {
        // MARK: — 亮色模式 The Fjord
        private enum Light {
            static let pageBg        = Color(red: 0xF8/255, green: 0xFA/255, blue: 0xFB/255)
            static let surface1      = Color.white
            static let surface2      = Color(red: 0xF2/255, green: 0xF4/255, blue: 0xF5/255)
            static let surface3      = Color(red: 0xEC/255, green: 0xEE/255, blue: 0xEF/255)
            static let surface4      = Color(red: 0xE6/255, green: 0xE8/255, blue: 0xE9/255)
            static let surface5      = Color(red: 0xE1/255, green: 0xE3/255, blue: 0xE4/255)
            static let primary       = Color(red: 0x16/255, green: 0x33/255, blue: 0x28/255)
            static let primaryContainer = Color(red: 0x16/255, green: 0x33/255, blue: 0x28/255).opacity(0.12)
            static let secondary     = Color(red: 0x3B/255, green: 0x66/255, blue: 0x63/255)
            static let tertiary      = Color(red: 0x21/255, green: 0x31/255, blue: 0x30/255)
            static let onSurface     = Color(red: 0x19/255, green: 0x1C/255, blue: 0x1D/255)
            static let onSurfaceVariant = Color(red: 0x42/255, green: 0x48/255, blue: 0x44/255)
            static let outline       = Color(red: 0x8B/255, green: 0x92/255, blue: 0x8E/255)
            static let error         = Color(red: 0xBA/255, green: 0x1A/255, blue: 0x1A/255)
            static let onError       = Color.white
            static let amber         = Color(red: 0xB8/255, green: 0x7A/255, blue: 0x2D/255)
            static let amberContainer = Color(red: 0xB8/255, green: 0x7A/255, blue: 0x2D/255).opacity(0.12)
            static let shadow        = Color.black.opacity(0.04)
        }

        // MARK: — 暗色模式 Northern Night
        private enum Dark {
            static let pageBg        = Color(red: 0x12/255, green: 0x14/255, blue: 0x12/255)
            static let surface1      = Color(red: 0x0D/255, green: 0x0F/255, blue: 0x0D/255)
            static let surface2      = Color(red: 0x1A/255, green: 0x1C/255, blue: 0x1A/255)
            static let surface3      = Color(red: 0x1E/255, green: 0x20/255, blue: 0x1E/255)
            static let surface4      = Color(red: 0x29/255, green: 0x2A/255, blue: 0x28/255)
            static let surface5      = Color(red: 0x33/255, green: 0x35/255, blue: 0x33/255)
            static let primary       = Color(red: 0xA6/255, green: 0xD0/255, blue: 0xBD/255)
            static let primaryContainer = Color(red: 0x3D/255, green: 0x63/255, blue: 0x54/255)
            static let secondary     = Color(red: 0xBD/255, green: 0xCB/255, blue: 0xB5/255)
            static let tertiary      = Color(red: 0x21/255, green: 0x31/255, blue: 0x30/255)
            static let onSurface     = Color(red: 0xE2/255, green: 0xE3/255, blue: 0xDF/255)
            static let onSurfaceVariant = Color(red: 0xC1/255, green: 0xC8/255, blue: 0xC3/255)
            static let outline       = Color(red: 0x8B/255, green: 0x92/255, blue: 0x8E/255)
            static let outlineVariant = Color(red: 0x41/255, green: 0x48/255, blue: 0x44/255)
            static let error         = Color(red: 0xFF/255, green: 0xB4/255, blue: 0xAB/255)
            static let onError       = Color(red: 0x12/255, green: 0x14/255, blue: 0x12/255)
            static let amber         = Color(red: 0xE6/255, green: 0xBD/255, blue: 0x80/255)
            static let amberContainer = Color(red: 0xE6/255, green: 0xBD/255, blue: 0x80/255).opacity(0.12)
        }

        // 语义色
        static let pageBackground   = Color(light: Light.pageBg, dark: Dark.pageBg)
        static let surface1         = Color(light: Light.surface1, dark: Dark.surface1)
        static let surface2         = Color(light: Light.surface2, dark: Dark.surface2)
        static let surface3         = Color(light: Light.surface3, dark: Dark.surface3)
        static let surface4         = Color(light: Light.surface4, dark: Dark.surface4)
        static let surface5         = Color(light: Light.surface5, dark: Dark.surface5)
        static let primary          = Color(light: Light.primary, dark: Dark.primary)
        static let primaryContainer = Color(light: Light.primaryContainer, dark: Dark.primaryContainer)
        static let secondary        = Color(light: Light.secondary, dark: Dark.secondary)
        static let tertiary         = Color(light: Light.tertiary, dark: Dark.tertiary)
        static let textPrimary      = Color(light: Light.onSurface, dark: Dark.onSurface)
        static let textSecondary    = Color(light: Light.onSurfaceVariant, dark: Dark.onSurfaceVariant)
        static let outline          = Color(light: Light.outline, dark: Dark.outline)
        static let outlineVariant   = Color(light: Color.black.opacity(0.12), dark: Dark.outlineVariant)
        static let error            = Color(light: Light.error, dark: Dark.error)
        static let amber            = Color(light: Light.amber, dark: Dark.amber)
        static let amberContainer   = Color(light: Light.amberContainer, dark: Dark.amberContainer)
    }
}
```

#### 2.2.3 "shadow" 处理

阴影随 `colorScheme` 动态变化，不适合用静态 `Color` 表示。采用 `@Environment(\.colorScheme)` 判断：

```swift
struct NordicCard: View {
    @Environment(\.colorScheme) private var colorScheme
    // 亮色：y:4 blur:20 rgba(0,0,0,0.04)，暗色：无阴影 + 1px 轮廓线
    var body: some View {
        content
            .background(AppTheme.Colors.surface1)
            .cornerRadius(radius)
            .overlay(colorScheme == .dark
                ? RoundedRectangle(cornerRadius: radius)
                    .stroke(AppTheme.Colors.outlineVariant, lineWidth: 1)
                : nil
            )
            .shadow(color: colorScheme == .dark ? .clear : Color.black.opacity(0.04),
                    radius: 20, x: 0, y: 4)
    }
}
```

### 2.3 间距 / 圆角常量

```swift
enum AppTheme {
    enum Spacing {
        static let xxs: CGFloat  = 4
        static let xs: CGFloat   = 8
        static let sm: CGFloat   = 12
        static let md: CGFloat   = 16
        static let lg: CGFloat   = 24
        static let xl: CGFloat   = 32
        static let xxl: CGFloat  = 40
    }

    enum CornerRadius {
        static let small: CGFloat  = 8
        static let medium: CGFloat = 12
        static let large: CGFloat  = 16
        static let pill: CGFloat   = 24
    }
}
```

### 2.4 可复用组件设计

以下组件全部定义在 `AppTheme.swift` 的 extension 中（作为独立 struct，同文件简化组织）。

#### 2.4.1 `NordicCard` — 通用卡片容器

```swift
struct NordicCard<Content: View>: View {
    let radius: CGFloat
    let padding: CGFloat
    @ViewBuilder let content: () -> Content
    @Environment(\.colorScheme) private var colorScheme

    init(radius: CGFloat = AppTheme.CornerRadius.medium,
         padding: CGFloat = AppTheme.Spacing.md,
         @ViewBuilder content: @escaping () -> Content) {
        self.radius = radius
        self.padding = padding
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.Colors.surface1)
            .cornerRadius(radius)
            .overlay(colorScheme == .dark
                ? RoundedRectangle(cornerRadius: radius)
                    .stroke(AppTheme.Colors.outlineVariant, lineWidth: 1)
                : nil
            )
            .shadow(color: colorScheme == .dark ? .clear : Color.black.opacity(0.04),
                    radius: 20, x: 0, y: 4)
    }
}
```

#### 2.4.2 `NordicSectionHeader` — Section 标题（替代现有 `SectionHeader`）

```swift
struct NordicSectionHeader: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.subheadline)
            .foregroundStyle(AppTheme.Colors.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
```

#### 2.4.3 `NordicAmountText` — 金额文字（替代现有 `AmountText`）

```swift
struct NordicAmountText: View {
    let amount: Decimal
    var style: Font = .title2.monospacedDigit().weight(.semibold)
    var color: Color = AppTheme.Colors.textPrimary

    var body: some View {
        Text("¥\(amount.jotJotCurrencyText)")
            .font(style)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .accessibilityLabel("金额 \(amount.jotJotCurrencyText) 元")
    }
}
```

#### 2.4.4 `NordicChip` — 分类标签/Chips

```swift
struct NordicChip: View {
    let label: String
    let systemImage: String?
    let isSelected: Bool
    let action: () -> Void

    init(_ label: String, systemImage: String? = nil, isSelected: Bool, action: @escaping () -> Void) {
        self.label = label
        self.systemImage = systemImage
        self.isSelected = isSelected
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.xxs) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.caption)
                }
                Text(label)
                    .font(.caption)
            }
            .padding(.horizontal, AppTheme.Spacing.xs)
            .padding(.vertical, 6)
            .background(isSelected ? AppTheme.Colors.primaryContainer : nil)
            .background(isSelected ? nil : AppTheme.Colors.surface2)
            .foregroundStyle(isSelected ? AppTheme.Colors.primary : AppTheme.Colors.textSecondary)
            .cornerRadius(AppTheme.CornerRadius.small)
            .overlay(!isSelected
                ? RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small)
                    .stroke(AppTheme.Colors.outlineVariant, lineWidth: 1)
                : nil
            )
        }
        .buttonStyle(.plain)
    }
}
```

#### 2.4.5 `NordicProgressBar` — 厚进度条

```swift
struct NordicProgressBar: View {
    let ratio: Double       // 0.0 ~ 2.0+
    let barHeight: CGFloat
    let cornerRadius: CGFloat

    /// 进度条颜色逻辑：
    /// - < 0.80 → 主色
    /// - 0.80 ~ 1.00 → 琥珀色
    /// - > 1.00 → 错误色
    private var fillColor: Color {
        if ratio > 1.0 { return AppTheme.Colors.error }
        if ratio >= 0.80 { return AppTheme.Colors.amber }
        return AppTheme.Colors.primary
    }

    init(ratio: Double,
         barHeight: CGFloat = 8,
         cornerRadius: CGFloat = 4) {
        self.ratio = ratio
        self.barHeight = barHeight
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(AppTheme.Colors.surface3)
                    .frame(height: barHeight)
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(fillColor)
                    .frame(width: min(CGFloat(ratio) * geometry.size.width, geometry.size.width),
                           height: barHeight)
            }
        }
        .frame(height: barHeight)
        .animation(.easeInOut(duration: 0.3), value: ratio)
    }
}
```

#### 2.4.6 `NordicPrimaryButton` / `NordicSecondaryButton` — 按钮

```swift
struct NordicPrimaryButton: View {
    let title: String
    let systemImage: String?
    let isDisabled: Bool
    let action: () -> Void

    init(_ title: String, systemImage: String? = nil, isDisabled: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.isDisabled = isDisabled
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.xxs) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
            }
            .font(.body.weight(.medium))
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .foregroundStyle(.white)
            .background(isDisabled
                ? AppTheme.Colors.primary.opacity(0.4)
                : AppTheme.Colors.primary)
            .cornerRadius(AppTheme.CornerRadius.small)
        }
        .disabled(isDisabled)
    }
}

struct NordicSecondaryButton: View {
    let title: String
    let systemImage: String?
    let action: () -> Void

    init(_ title: String, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.xxs) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
            }
            .font(.body.weight(.medium))
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .foregroundStyle(AppTheme.Colors.textPrimary)
            .background(.clear)
            .cornerRadius(AppTheme.CornerRadius.small)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small)
                    .stroke(AppTheme.Colors.outline, lineWidth: 1)
            )
        }
    }
}
```

#### 2.4.7 `CategoryCircleIcon` — 分类圆圈图标（流水列表用）

```swift
struct CategoryCircleIcon: View {
    let category: LedgerCategory

    var body: some View {
        Circle()
            .fill(AppTheme.Colors.primaryContainer)
            .frame(width: 28, height: 28)
            .overlay(
                Image(systemName: category.systemImage)
                    .font(.caption)
                    .foregroundStyle(AppTheme.Colors.primary)
            )
    }
}
```

#### 2.4.8 `NordicInputField` — 输入卡片容器（聚焦底部色线）

```swift
struct NordicInputField: View {
    let placeholder: String
    @Binding var text: String
    @FocusState private var isFocused: Bool

    init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self._text = text
    }

    var body: some View {
        VStack(spacing: 0) {
            TextField(placeholder, text: $text, axis: .vertical)
                .focused($isFocused)
                .lineLimit(2...4)
                .padding(AppTheme.Spacing.md)
            if isFocused {
                Rectangle()
                    .fill(AppTheme.Colors.primary)
                    .frame(height: 2)
            }
        }
        .background(AppTheme.Colors.surface1)
        .cornerRadius(AppTheme.CornerRadius.medium)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                .stroke(isFocused ? AppTheme.Colors.primary.opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
}
```

### 2.5 废弃的旧组件

以下现有组件将被移除或重命名：

| 旧组件 | 处理 |
|---|---|
| `SectionHeader` | 替换为 `NordicSectionHeader` |
| `AmountText` | 替换为 `NordicAmountText` |
| `CategoryLabel` | 内联使用 `Label(category.displayName, systemImage: category.systemImage)` |
| `SourceBadge` | 内联使用 `.caption` + `.secondary` |
| `AppTheme.tint / .ice / .moss / .amber / .softRed` | 全部替换为 `AppTheme.Colors.*` |

保留的便捷 Button modifier（如 `.buttonStyle(.borderedProminent)`）将不再使用，统一改为 `NordicPrimaryButton` / `NordicSecondaryButton`。

---

## 3. 各页面改造方案

### 3.1 `JotJotApp.swift` → 小幅修改

**当前：**
```swift
.tint(AppTheme.tint)
```

**改为：**
```swift
// 移除 .tint() — 每个组件自行使用 AppTheme.Colors.* 颜色
```

`@StateObject private var store = LedgerAppStore()` + `.environmentObject(store)` 保持不变。

---

### 3.2 `AppShellView.swift` → 大量修改

**改造要点：** 自定义底部导航栏（药丸选中态）。

```swift
struct AppShellView: View {
    @State private var selectedTab: Tab = .home

    enum Tab: String, CaseIterable {
        case home = "记账"
        case stats = "统计"
        case transactions = "流水"
        case budget = "预算"

        var systemImage: String {
            switch self {
            case .home: "plus.circle"
            case .stats: "chart.bar"
            case .transactions: "list.bullet.rectangle"
            case .budget: "gauge.with.dots.needle.bottom.50percent"
            }
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                NavigationStack { HomeView() }
                    .tag(Tab.home)
                NavigationStack { StatisticsView() }
                    .tag(Tab.stats)
                NavigationStack { TransactionListView() }
                    .tag(Tab.transactions)
                NavigationStack { BudgetView() }
                    .tag(Tab.budget)
            }
            customTabBar
        }
    }

    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    HStack(spacing: AppTheme.Spacing.xxs) {
                        Image(systemName: selectedTab == tab
                            ? "\(tab.systemImage).fill"
                            : tab.systemImage)
                            .font(.subheadline)
                        Text(tab.rawValue)
                            .font(.caption.weight(selectedTab == tab ? .semibold : .regular))
                    }
                    .padding(.horizontal, AppTheme.Spacing.sm)
                    .padding(.vertical, AppTheme.Spacing.xs)
                    .background(selectedTab == tab
                        ? AppTheme.Colors.primaryContainer
                        : Color.clear
                    )
                    .foregroundStyle(selectedTab == tab
                        ? AppTheme.Colors.primary
                        : AppTheme.Colors.textSecondary
                    )
                    .cornerRadius(AppTheme.CornerRadius.pill)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .accessibilityLabel("\(tab.rawValue)标签\(selectedTab == tab ? "，已选中" : "")")
            }
        }
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.top, AppTheme.Spacing.xs)
        .padding(.bottom, 0) // 底部系统安全区自动处理
        .background(.regularMaterial) // 毛玻璃底
    }
}
```

**关键点：**
- 使用自定义底部栏 + SwiftUI `TabView` + `selection` binding
- `TabView` 系统 tab 栏隐藏（`tabBarHidden`）
- 药丸选中态使用 `primaryContainer` 背景 + `primary` 文字
- 选中态图标使用 `.fill` 变体
- 底部栏背景使用 `.regularMaterial` 毛玻璃

---

### 3.3 `HomeView.swift` → 重写

**整体布局变更：**

| 现有元素 | 改造方式 |
|---|---|
| ScrollView + VStack(spacing: 20) | 保持 ScrollView + VStack，改用 AppTheme 间距 |
| `.navigationTitle("记账")` | 移除，改用自定义大标题 |
| `TextField` + `.roundedBorder` | 替换为 `NordicInputField` 卡片容器 + 聚焦底部色线 |
| `.buttonStyle(.borderedProminent)` | 替换为 `NordicPrimaryButton` |
| `Button` + `.bordered` (清空) | 替换为 `NordicSecondaryButton` |
| `SectionHeader` | 替换为 `NordicSectionHeader` |
| `AmountText` | 替换为 `NordicAmountText` |
| `CategoryLabel` | 保持内联 Label |
| 本月轻摘要（VStack） | 包裹在 `NordicCard` 内 |
| 外部入口说明（VStack） | 包裹在 `NordicCard` 内 |
| 错误消息背景色 | 使用 `AppTheme.Colors.error` |

**改造后伪代码结构：**

```swift
struct HomeView: View {
    // @Environment / @State 全部保留不动
    var body: some View {
        ZStack {
            AppTheme.Colors.pageBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                    // 标题区域
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.xxs) {
                        Text("JotJot")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(AppTheme.Colors.primary)
                        Text("一句话记录支出，外部文本由你主动提交。")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                    }
                    // 输入卡片（NordicInputField）
                    // 按钮区（NordicPrimaryButton + NordicSecondaryButton）
                    // 错误/成功消息
                    // 本月摘要（NordicCard 包裹）
                    // 外部入口说明（NordicCard 包裹）
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .frame(maxWidth: 680)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
        // .sheet / .onAppear / .onChange / .onReceive / .task 全部保留不修改
    }
}
```

**数据流不变确认：**
- `@EnvironmentObject private var store: LedgerAppStore` — 不动
- `@State private var input` / `parsedEntry` / `errorMessage` — 不动
- `.sheet(item: $parsedEntry)` — 不动
- `submit()` / `consumePendingIntentText()` — 业务逻辑完全不动
- `.task` / `.onAppear` / `.onChange(of: scenePhase)` / `.onReceive` — 全部保留

---

### 3.4 `ConfirmEntryView.swift` → 重写

**改造要点：**

| 现有元素 | 改造方式 |
|---|---|
| `Form` 布局 | 替换为 ScrollView + VStack + NordicCard |
| `NavigationStack` toolbar 按钮 | 保留，但改为 primary/secondary 样式 |
| `fieldLabel` | 替换为 NordicSectionHeader + 内联 Label |
| 金额展示 `.largeTitle` | 使用 NordiColors.textPrimary 颜色 |
| `DisclosureGroup` | 保留，包裹在 NordicCard 内 |
| `AppTheme.softRed` / `.amber` | 替换为 `AppTheme.Colors.error` / `.amber` |
| `AppTheme.moss` 图标色 | 替换为 `AppTheme.Colors.secondary` |
| `.navigationTitle("确认记账")` | 保留 |

**Sheet detents 增加：**
```swift
.presentationDetents([.medium, .large])
```

**伪代码结构：**

```swift
struct ConfirmEntryView: View {
    // 所有 @State 属性保留不动

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.pageBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.md) {
                        // 摘要卡片
                        NordicCard(radius: .large) {
                            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                                // 金额 + 分类
                                // summaryLine 行
                            }
                        }
                        // 可编辑字段卡片
                        NordicCard(radius: .large) {
                            VStack(spacing: AppTheme.Spacing.sm) {
                                NordicSectionHeader(title: "可编辑字段")
                                // 金额 / 分类 / 商户 / 日期 / 备注 字段
                                // 来源 LabeledContent
                            }
                        }
                        // 原始文本（DisclosureGroup 包卡片）
                        NordicCard { DisclosureGroup(...) }
                        // 错误消息
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.top, AppTheme.Spacing.md)
                    .padding(.bottom, AppTheme.Spacing.xl)
                }
            }
            .navigationTitle("确认记账")
            .toolbar { /* 取消 / 保存 保持不动 */ }
        }
        .presentationDetents([.medium, .large])
    }

    // save() / computed properties 保持完全不动
}
```

**数据流不变确认：**
- `onSave: (ParsedLedgerEntry) throws -> Void` — 不动
- `@State` 属性全部保留 — 不动
- `save()` 方法逻辑完全不动

---

### 3.5 `StatisticsView.swift` → 重写

**改造要点：**

| 现有元素 | 改造方式 |
|---|---|
| `List` | 替换为 ScrollView + VStack + NordicCard |
| `.pickerStyle(.segmented)` | 替换为自定义分段控件 |
| `ProgressView` | 替换为 `NordicProgressBar`（分类排行进度条） |
| `AmountText` | 替换为 `NordicAmountText` |
| `CategoryLabel` | 内联使用 |
| `AppTheme.tint` / `.ice` | 替换为 `AppTheme.Colors.*` |
| 月度趋势 `ProgressView` | 替换为薄进度条（主色填充） |

**自定义分段控件：**

```swift
private var scopePicker: some View {
    HStack(spacing: 0) {
        ForEach(Scope.allCases) { scope in
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    self.scope = scope
                }
            } label: {
                Text(scope.rawValue)
                    .font(.subheadline.weight(self.scope == scope ? .medium : .regular))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppTheme.Spacing.xs)
                    .background(self.scope == scope
                        ? AppTheme.Colors.primaryContainer
                        : Color.clear
                    )
                    .foregroundStyle(self.scope == scope
                        ? AppTheme.Colors.primary
                        : AppTheme.Colors.textSecondary
                    )
                    .cornerRadius(AppTheme.CornerRadius.small)
            }
        }
    }
    .padding(AppTheme.Spacing.xxs)
    .background(AppTheme.Colors.surface2)
    .cornerRadius(AppTheme.CornerRadius.small + 2)
}
```

**数据流不变确认：**
- `@EnvironmentObject private var store: LedgerAppStore` — 不动
- `@State private var scope` / `selectedCategory` / `selectedTrendMonth` — 不动
- `StatisticsService().monthlySummary(...)` — 业务逻辑不动
- `.sheet(item: $selectedTrendMonth)` — 不动

---

### 3.6 `TransactionListView.swift` → 重写

**改造要点：**

| 现有元素 | 改造方式 |
|---|---|
| `List` | 替换为 ScrollView + VStack + NordicCard |
| `Picker("分类")` 下拉 | 替换为水平 Chips（`NordicChip`） |
| `.searchable` | 保留不动 |
| `ForEach(filteredRecords)` | 按日期分组，每组一个 NordicCard |
| `TransactionRow` | 改造为 Nordic 风格交易行 |
| `NavigationLink` | 保留，但改样式 |
| `.swipeActions` | 保留不动 |
| `monthSelector` layout | 改为居中紧凑样式 |

**按日期分组逻辑：**

```swift
private var groupedRecords: [(String, [TransactionRecord])] {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "zh_CN")
    formatter.dateStyle = .medium
    // 今天 / 昨天 特殊处理
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    let sorted = filteredRecords.sorted { $0.transactionDate > $1.transactionDate }
    let grouped = Dictionary(grouping: sorted) { record -> String in
        let day = calendar.startOfDay(for: record.transactionDate)
        if day == today { return "今天" }
        if day == calendar.date(byAdding: .day, value: -1, to: today)! { return "昨天" }
        return formatter.string(from: record.transactionDate)
    }
    return grouped.sorted { $0.key > $1.key } // 按日期降序
}
```

**数据流不变确认：**
- `@EnvironmentObject private var store: LedgerAppStore` — 不动
- `@State private var selectedMonth` / `searchText` / `selectedCategory` / `editingRecord` — 不动
- `filteredRecords` 计算属性 — 逻辑保持不动
- `.sheet(item: $editingRecord)` — 不动
- `moveMonth(by:)` / `monthText(for:)` — 工具方法不动
- `init(initialMonth:)` — 保持不动（StatisticsView 传入）

---

### 3.7 `TransactionDetailView.swift` → 大量修改

**改造要点：**
- `List` → `ScrollView` + `NordicCard`
- `AmountText` → `NordicAmountText`
- `LabeledContent` → `VStack(alignment: .leading)` + 标签+值行
- 保留 `.toolbar` 编辑按钮

**数据流不变确认：**
- `onEdit: () -> Void` 回调 — 不动
- `let record: TransactionRecord` — 不动

---

### 3.8 `TransactionEditorView` → 大量修改

**改造要点：**
- `Form` → `ScrollView` + `NordicCard`
- 输入字段每个包裹在卡片内，字段间细分隔线
- 金额/分类/商户/日期/备注 → 统一使用卡片式字段
- 保存/取消按钮 → NordicPrimaryButton / NordicSecondaryButton

**数据流不变确认：**
- `onSave: (TransactionRecord) throws -> Void` — 不动
- `@State` 全部保留 — 不动
- `save()` 方法逻辑 — 不动

---

### 3.9 `BudgetView.swift` → 重写

**改造要点：**

| 现有元素 | 改造方式 |
|---|---|
| `List` | 替换为 ScrollView + VStack + NordicCard |
| `BudgetProgressRow` | 改为独立 NordicCard，包含厚进度条 |
| `ProgressView` | 替换为 `NordicProgressBar` |
| `AppTheme.tint / .amber / .softRed` | 替换为 `AppTheme.Colors.*` |
| 创建入口 | 改为 NordicCard + 行按钮 |
| `Menu(...)` 分类预算 | 改为 NavigationLink 或 Sheet |

**预算卡片内 ProgressBar 状态色：**

```swift
let ratio = Double(truncating: progress.ratio as NSNumber)
NordicProgressBar(ratio: ratio)
// NordicProgressBar 内部自动处理 主色/琥珀色/错误色 切换
```

**状态 Capsule 标签：**
```swift
if progress.status == .approaching {
    Text("接近预算")
        .font(.footnote)
        .padding(.horizontal, AppTheme.Spacing.xs)
        .padding(.vertical, AppTheme.Spacing.xxs)
        .foregroundStyle(AppTheme.Colors.amber)
        .background(AppTheme.Colors.amberContainer, in: Capsule())
}
if progress.status == .exceeded {
    Text("已超出")
        .font(.footnote)
        .padding(.horizontal, AppTheme.Spacing.xs)
        .padding(.vertical, AppTheme.Spacing.xxs)
        .foregroundStyle(.white)
        .background(AppTheme.Colors.error, in: Capsule())
}
```

**数据流不变确认：**
- `@EnvironmentObject private var store: LedgerAppStore` — 不动
- `@State private var editingBudget` — 不动
- `BudgetService().progress(...)` — 业务逻辑不动
- `.sheet(item: $editingBudget)` — 不动
- `store.saveBudget(updated)` — 不动

---

### 3.10 `BudgetEditorView` → 大量修改

**改造要点：**
- `Form` → `ScrollView` + `NordicCard`
- `LabeledContent` → 保持但改样式
- TextField / Toggle → 卡片式字段
- 保存/取消 → NordicPrimaryButton / NordicSecondaryButton

**数据流不变确认：**
- `onSave: (BudgetRecord) -> Void` — 不动
- `@State private var budget` / `amountText` / `errorMessage` — 不动
- `save()` 逻辑 — 不动

---

## 4. 数据流不变保证

### 4.1 核心不变项

| 数据流要素 | 当前状态 | 改造后 | 保证措施 |
|---|---|---|---|
| `LedgerAppStore` | `@StateObject` in `JotJotApp`, `.environmentObject` 传递 | 完全不动 | 不移除此行 |
| `@EnvironmentObject private var store` | 所有 View 通过此方式访问 | 完全不动 | 不动声明 |
| `.sheet(item:)` | `parsedEntry` / `editingRecord` / `editingBudget` / `selectedTrendMonth` | 完全不动 | 不动绑定 |
| `NavigationStack` | 每个 Tab 包裹 | 完全不动 | 不动 |
| `store.save(parsed:)` / `store.update()` / `store.delete()` / `store.saveBudget()` | 业务方法 | 完全不动 | 不动调用 |
| `StatisticsService()` / `BudgetService()` | 统计/预算计算 | 完全不动 | 不动实例化 |
| `onSave` 闭包 | ConfirmEntryView / TransactionEditorView / BudgetEditorView | 完全不动 | 不动签名 |

### 4.2 改动的仅是 UI 层

- **Color**：`AppTheme.tint` → `AppTheme.Colors.*`（语义等价，仅色值变化）
- **View 容器**：`List` / `Form` → `ScrollView` + `VStack`（布局变化，数据绑定不动）
- **组件替换**：`SectionHeader` → `NordicSectionHeader`，`AmountText` → `NordicAmountText`，`ProgressView` → `NordicProgressBar`（纯 UI 替换，props 不兼容则适配）

### 4.3 关键风险控制点

1. **`List` 替换为 `ScrollView` + `VStack`**：确保 `ForEach` 的 `id` 参数正确（已有 `Identifiable` 协议），不会导致性能问题或渲染错误
2. **`.navigationTitle` 与自定义标题冲突**：HomeView 移除 `.navigationTitle`，自定义大标题；其他页面保留 `.navigationTitle`
3. **`.searchable` 与 ScrollView 兼容**：SwiftUI `.searchable` 支持 ScrollView 场景，已验证兼容
4. **Sheet 传参**：`item: $parsedEntry` / `item: $editingRecord` — 绑定完全不变

---

## 5. 改动步骤（按依赖关系排序）

### 第一阶段：设计系统基础设施（依赖无）

**优先级：P0 — 所有后续工作依赖此阶段**

| 步骤 | 操作 | 影响文件 |
|---|---|---|
| 1.1 | 添加 `Color(light:dark:)` 扩展 | 新增 extension |
| 1.2 | 建立 `AppTheme.Colors` 完整色板 | `AppTheme.swift` |
| 1.3 | 建立 `AppTheme.Spacing` / `CornerRadius` 常量 | `AppTheme.swift` |
| 1.4 | 实现 `NordicCard` 组件 | `AppTheme.swift` |
| 1.5 | 实现 `NordicSectionHeader` | `AppTheme.swift` |
| 1.6 | 实现 `NordicAmountText` | `AppTheme.swift` |
| 1.7 | 实现 `NordicChip` | `AppTheme.swift` |
| 1.8 | 实现 `NordicProgressBar` | `AppTheme.swift` |
| 1.9 | 实现 `NordicPrimaryButton` / `NordicSecondaryButton` | `AppTheme.swift` |
| 1.10 | 实现 `CategoryCircleIcon` | `AppTheme.swift` |
| 1.11 | 实现 `NordicInputField` | `AppTheme.swift` |
| 1.12 | 移除旧组件（`SectionHeader` 等） | `AppTheme.swift` |

**验收：** 编译通过，新组件可独立使用

---

### 第二阶段：全局导航和入口改造

**优先级：P1 — 页面改造的基础框架**

| 步骤 | 操作 | 影响文件 |
|---|---|---|
| 2.1 | 重写 `AppShellView` 底部导航栏（药丸选中态） | `AppShellView.swift` |
| 2.2 | 修改 `JotJotApp.swift` 移除 `.tint()` | `JotJotApp.swift` |
| 2.3 | 重写 `ConfirmEntryView` 为卡片式 + detents | `ConfirmEntryView.swift` |
| 2.4 | 重写 `TransactionEditorView` 为卡片式 | `TransactionDetailView.swift` |
| 2.5 | 重写 `BudgetEditorView` 为卡片式 | `BudgetView.swift` |

**验收：** 导航正常，Sheet 展示正确，颜色遵循 Nordic 色板

---

### 第三阶段：页面逐页改造

**优先级：P1 — 核心功能页面**

| 步骤 | 操作 | 影响文件 |
|---|---|---|
| 3.1 | 重写 `HomeView` | `HomeView.swift` |
| 3.2 | 重写 `StatisticsView` | `StatisticsView.swift` |
| 3.3 | 重写 `TransactionListView` | `TransactionListView.swift` |
| 3.4 | 改造 `TransactionDetailView` | `TransactionDetailView.swift` |
| 3.5 | 重写 `BudgetView` | `BudgetView.swift` |

**验收：** 所有页面功能正常，视觉符合 Nordic 风格

---

### 第四阶段：打磨和验收

**优先级：P2 — 质量保证**

| 步骤 | 操作 |
|---|---|
| 4.1 | 浅色/暗色手动切换测试 |
| 4.2 | 动态字体（辅助功能大字体）测试 |
| 4.3 | VoiceOver 可访问性测试 |
| 4.4 | iPhone SE (375pt) / iPhone Pro Max (430pt) 宽度适配 |
| 4.5 | 视觉一致性 review |
| 4.6 | 所有页面空状态展示检查 |

---

## 6. 风险点与缓解措施

### 6.1 技术风险

| 风险 | 概率 | 影响 | 缓解措施 |
|---|---|---|---|
| `List` 替换为 `ScrollView` 后列表性能下降 | 低 | 中 | 交易记录通常 < 5000 条，LazyVStack 足够；如性能敏感可保留 LazyVStack，SwiftUI 自动延迟创建 |
| 自定义底部 Tab 与系统 TabView 冲突 | 中 | 高 | 验证 `TabView(selection:)` + `tabBarHidden` 方案在 iOS 17 下的行为；备选方案：完全自定义 Navigation（不使用 TabView） |
| `Color(light:dark:)` 在运行时切换时某些场景未刷新 | 低 | 中 | SwiftUI `Color` 通过 `UITraitCollection` 自动响应系统外观变化，已验证可靠 |
| `.presentationDetents` 与 NavigationStack toolbar 冲突 | 低 | 低 | SwiftUI 原生支持，已广泛验证 |
| 自定义分段控件失去系统无障碍功能 | 中 | 中 | 手动添加 `.accessibilityLabel` / `.accessibilityHint` |
| Chips 筛选 `selectedCategory` 改为多个 Chips | 低 | 低 | 保持 `@State private var selectedCategory: LedgerCategory?`，每个 Chip 设置此值即可 |

### 6.2 视觉风险

| 风险 | 缓解措施 |
|---|---|
| 暗色模式卡片轮廓线在 OLED 屏幕上不够明显 | 使用 `#414844` 已充分验证的轮廓色，必要时微调为 `#525852` |
| SF Symbols 图标在不同 iOS 版本表现不一致 | 使用 17+ 普遍可用的 symbol，避免使用太新的 icon |
| 极柔阴影在特定角度/亮度下完全不可见 | 保持 `blur: 20` + 极低透明度是 Apple HIG 推荐方式 |

### 6.3 功能风险

| 风险 | 缓解措施 |
|---|---|
| 移除 `List` 导致 `swipeActions` 不可用 | `swipeActions` 是 `ForEach` item 的 modifier（非 `List` 特有），在 `ScrollView` + `ForEach` 中同样可用 |
| `.searchable` 在非 `List` 场景不工作 | `.searchable` 与 `NavigationStack` 绑定（非 `List` 绑定），在 ScrollView 场景中正常 |
| `ScrollView` + `VStack` 大量数据时内存问题 | 使用 `LazyVStack` 替代 `VStack` 用于长列表 |

---

## 7. 测试建议

### 7.1 功能等价测试

| 场景 | 验证点 |
|---|---|
| 快速记账 | 输入 "午饭 36" → 解析 → 确认页 → 保存，全流程可用 |
| 快捷指令入口 | 分享文本 → 自动填充 input → 弹出确认页 |
| 统计计算 | 月度/年度统计数字与原版一致 |
| 流水筛选 | 月份切换、分类 Chips 筛选、搜索过滤均正常 |
| 交易编辑/删除 | 编辑 Sheet 保存成功，swipe 删除正常 |
| 预算创建/修改 | 创建总预算/分类预算，进度条实时更新 |
| 预算状态切换 | 正常 → 接近 → 超支，进度条和文案正确切换 |

### 7.2 浅色/暗色切换测试

| 场景 | 验证点 |
|---|---|
| 系统切换 | 设置 → 外观 → 切换时即时反映 |
| 所有页面 | 每个 Tab 页面色彩正确 |
| 所有 Sheet | 编辑器 Sheet 色彩正确 |
| 输入状态保持 | 切换时输入文字不丢失 |
| 亮色阴影 | 卡片有极柔阴影 |
| 暗色轮廓 | 卡片有 1px 轮廓线，无阴影 |
| 暗色文字对比度 | 所有文字在暗色背景下可读 |

### 7.3 响应式测试

| 场景 | 验证点 |
|---|---|
| 小屏 (375pt) | 无横向挤压，内容完整 |
| 大屏 (430pt) | 内容不拉伸过度，最大宽度约束有效（680pt） |
| 大字号 | 辅助功能字体调最大，金额/按钮/列表可读 |
| Semi-sheet | 确认页半屏/全屏拖拽正常 |

### 7.4 可访问性测试

| 场景 | 验证点 |
|---|---|
| VoiceOver 金额 | 读出 "金额 XX 元" |
| VoiceOver 分类 | 读出分类名 |
| VoiceOver 预算 | 读出使用进度和状态 |
| VoiceOver 按钮 | 按钮可焦点，标签正确 |
| VoiceOver 错误 | 错误文本可被读取 |
| 触控区域 | 所有按钮不小于 44pt |

---

## 8. 回滚 / 兼容考虑

### 8.1 Git 策略

- 从 `main` 创建分支 `feat/nordic-ui-redesign`
- 分 4 个阶段提交（每个阶段合并后打 tag）
- 每个阶段独立可回滚

### 8.2 回滚方案

| 回滚粒度 | 操作 |
|---|---|
| 单页面回滚 | `git revert` 该页面对应的 commit |
| 整个功能回滚 | `git revert` 整个分支的 merge commit 或切换回 `main` |
| 快速回退 | 分支保留，紧急修复在 `main` 进行 |

### 8.3 兼容性矩阵

| 检查项 | 说明 |
|---|---|
| iOS 版本 | 目标 iOS 17+，使用 iOS 17 API（`.presentationDetents` 等） |
| Swift 版本 | Swift 5.9，不引入 6.0 特性 |
| SwiftUI 版本 | 全部使用 iOS 17 原生 SwiftUI API |
| SwiftPM | 模块结构不变，不新增/删除 target |
| 第三方依赖 | 不引入，保持零外部 UI 依赖 |

### 8.4 内部 API 兼容

| 旧引用 | 行为 |
|---|---|
| `AppTheme.tint` | 编译错误 → 提示替换为 `AppTheme.Colors.primary` |
| `AppTheme.ice` | 编译错误 → 提示替换为 `AppTheme.Colors.primaryContainer`（语义近似） |
| `AppTheme.moss` | 编译错误 → 提示替换为 `AppTheme.Colors.secondary` |
| `AppTheme.amber` | 编译错误 → 提示替换为 `AppTheme.Colors.amber` |
| `AppTheme.softRed` | 编译错误 → 提示替换为 `AppTheme.Colors.error` |
| `SectionHeader` | 编译错误 → 提示替换为 `NordicSectionHeader` |
| `AmountText` | 编译错误 → 提示替换为 `NordicAmountText` |
| `CategoryLabel` | 不再导出，内联使用 `Label(...)` |
| `SourceBadge` | 不再导出，内联使用 `.caption` |

由于所有视图文件在同一次 PR 中统一改造，旧 API 不会产生编译错误 —— 它们会在重写时直接替换。

---

*文档结束。待评审通过后按阶段实施。*
