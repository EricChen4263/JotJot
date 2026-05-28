import JotJotCore
import SwiftUI

// MARK: - Color Extension: 自动适配浅色/暗色

extension Color {
    init(light: Color, dark: Color) {
        #if os(iOS)
        self.init(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
        #else
        self.init(light)
        #endif
    }
}

// MARK: - AppTheme: Nordic 设计系统

enum AppTheme {

    // MARK: 色彩系统

    enum Colors {

        // MARK: 亮色模式 — The Fjord
        private enum Light {
            static let pageBg        = Color(red: 0xF8 / 255, green: 0xFA / 255, blue: 0xFB / 255)
            static let surface1      = Color.white
            static let surface2      = Color(red: 0xF2 / 255, green: 0xF4 / 255, blue: 0xF5 / 255)
            static let surface3      = Color(red: 0xEC / 255, green: 0xEE / 255, blue: 0xEF / 255)
            static let surface4      = Color(red: 0xE6 / 255, green: 0xE8 / 255, blue: 0xE9 / 255)
            static let surface5      = Color(red: 0xE1 / 255, green: 0xE3 / 255, blue: 0xE4 / 255)
            static let primary       = Color(red: 0x16 / 255, green: 0x33 / 255, blue: 0x28 / 255)
            static let primaryContainer = Color(red: 0x16 / 255, green: 0x33 / 255, blue: 0x28 / 255).opacity(0.12)
            static let secondary     = Color(red: 0x3B / 255, green: 0x66 / 255, blue: 0x63 / 255)
            static let tertiary      = Color(red: 0x21 / 255, green: 0x31 / 255, blue: 0x30 / 255)
            static let onSurface     = Color(red: 0x19 / 255, green: 0x1C / 255, blue: 0x1D / 255)
            static let onSurfaceVariant = Color(red: 0x42 / 255, green: 0x48 / 255, blue: 0x44 / 255)
            static let outline       = Color(red: 0x8B / 255, green: 0x92 / 255, blue: 0x8E / 255)
            static let error         = Color(red: 0xBA / 255, green: 0x1A / 255, blue: 0x1A / 255)
            static let amber         = Color(red: 0xB8 / 255, green: 0x7A / 255, blue: 0x2D / 255)
            static let amberContainer = Color(red: 0xB8 / 255, green: 0x7A / 255, blue: 0x2D / 255).opacity(0.12)
            static let onPrimary     = Color.white
        }

        // MARK: 暗色模式 — Northern Night
        private enum Dark {
            static let pageBg        = Color(red: 0x12 / 255, green: 0x14 / 255, blue: 0x12 / 255)
            static let surface1      = Color(red: 0x0D / 255, green: 0x0F / 255, blue: 0x0D / 255)
            static let surface2      = Color(red: 0x1A / 255, green: 0x1C / 255, blue: 0x1A / 255)
            static let surface3      = Color(red: 0x1E / 255, green: 0x20 / 255, blue: 0x1E / 255)
            static let surface4      = Color(red: 0x29 / 255, green: 0x2A / 255, blue: 0x28 / 255)
            static let surface5      = Color(red: 0x33 / 255, green: 0x35 / 255, blue: 0x33 / 255)
            static let primary       = Color(red: 0xA6 / 255, green: 0xD0 / 255, blue: 0xBD / 255)
            static let primaryContainer = Color(red: 0x3D / 255, green: 0x63 / 255, blue: 0x54 / 255)
            static let secondary     = Color(red: 0xBD / 255, green: 0xCB / 255, blue: 0xB5 / 255)
            static let tertiary      = Color(red: 0x21 / 255, green: 0x31 / 255, blue: 0x30 / 255)
            static let onSurface     = Color(red: 0xE2 / 255, green: 0xE3 / 255, blue: 0xDF / 255)
            static let onSurfaceVariant = Color(red: 0xC1 / 255, green: 0xC8 / 255, blue: 0xC3 / 255)
            static let outline       = Color(red: 0x8B / 255, green: 0x92 / 255, blue: 0x8E / 255)
            static let outlineVariant = Color(red: 0x41 / 255, green: 0x48 / 255, blue: 0x44 / 255)
            static let error         = Color(red: 0xFF / 255, green: 0xB4 / 255, blue: 0xAB / 255)
            static let amber         = Color(red: 0xE6 / 255, green: 0xBD / 255, blue: 0x80 / 255)
            static let amberContainer = Color(red: 0xE6 / 255, green: 0xBD / 255, blue: 0x80 / 255).opacity(0.12)
            static let onPrimary     = Color(red: 0x19 / 255, green: 0x1C / 255, blue: 0x1D / 255)
        }

        // MARK: 语义色（自动适配浅色/暗色）

        static let pageBackground   = Color(light: Light.pageBg,           dark: Dark.pageBg)
        static let surface1         = Color(light: Light.surface1,         dark: Dark.surface1)
        static let surface2         = Color(light: Light.surface2,         dark: Dark.surface2)
        static let surface3         = Color(light: Light.surface3,         dark: Dark.surface3)
        static let surface4         = Color(light: Light.surface4,         dark: Dark.surface4)
        static let surface5         = Color(light: Light.surface5,         dark: Dark.surface5)
        static let primary          = Color(light: Light.primary,          dark: Dark.primary)
        static let primaryContainer = Color(light: Light.primaryContainer, dark: Dark.primaryContainer)
        static let secondary        = Color(light: Light.secondary,        dark: Dark.secondary)
        static let textPrimary      = Color(light: Light.onSurface,        dark: Dark.onSurface)
        static let textSecondary    = Color(light: Light.onSurfaceVariant, dark: Dark.onSurfaceVariant)
        static let outline          = Color(light: Light.outline,          dark: Dark.outline)
        static let outlineVariant   = Color(light: Color.black.opacity(0.12), dark: Dark.outlineVariant)
        static let error            = Color(light: Light.error,            dark: Dark.error)
        static let amber            = Color(light: Light.amber,            dark: Dark.amber)
        static let amberContainer   = Color(light: Light.amberContainer,   dark: Dark.amberContainer)
        static let onPrimary        = Color(light: Light.onPrimary,        dark: Dark.onPrimary)
    }

    // MARK: 间距体系

    enum Spacing {
        static let xxs: CGFloat  = 4
        static let xs: CGFloat   = 8
        static let sm: CGFloat   = 12
        static let md: CGFloat   = 16
        static let lg: CGFloat   = 24
        static let xl: CGFloat   = 32
        static let xxl: CGFloat  = 40
    }

    // MARK: 圆角体系

    enum CornerRadius {
        static let small: CGFloat  = 8
        static let medium: CGFloat = 12
        static let large: CGFloat  = 16
        static let pill: CGFloat   = 24
    }
}

// MARK: - 可复用组件

// MARK: NordicCard — 通用卡片容器

struct NordicCard<Content: View>: View {
    let cornerRadius: CGFloat
    let padding: CGFloat
    @ViewBuilder let content: () -> Content
    @Environment(\.colorScheme) private var colorScheme

    init(cornerRadius: CGFloat = AppTheme.CornerRadius.medium,
         padding: CGFloat = AppTheme.Spacing.md,
         @ViewBuilder content: @escaping () -> Content) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.content = content
    }

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.Colors.surface1)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(AppTheme.Colors.outlineVariant,
                            lineWidth: colorScheme == .dark ? 1 : 0)
            )
            .shadow(color: colorScheme == .dark
                ? .clear
                : Color.black.opacity(0.04),
                    radius: 20, x: 0, y: 4)
    }
}

// MARK: NordicSectionHeader — Section 标题

struct NordicSectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.subheadline)
            .foregroundStyle(AppTheme.Colors.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: NordicAmountText — 金额文字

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

// MARK: NordicChip — 分类标签/Chips

struct NordicChip: View {
    let label: String
    let systemImage: String?
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    init(_ label: String,
         systemImage: String? = nil,
         isSelected: Bool,
         action: @escaping () -> Void) {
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
            .padding(.horizontal, AppTheme.Spacing.sm)
            .padding(.vertical, 6)
            .background(
                Group {
                    if isSelected {
                        AppTheme.Colors.primaryContainer
                    } else {
                        AppTheme.Colors.surface2
                    }
                }
            )
            .foregroundStyle(isSelected ? AppTheme.Colors.primary : AppTheme.Colors.textSecondary)
            .cornerRadius(AppTheme.CornerRadius.small)
            .overlay(
                Group {
                    if !isSelected {
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small)
                            .stroke(AppTheme.Colors.outline, lineWidth: colorScheme == .dark ? 1 : 0)
                    }
                }
            )
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

// MARK: NordicProgressBar — 厚进度条

struct NordicProgressBar: View {
    let ratio: Double
    let barHeight: CGFloat
    let cornerRadius: CGFloat
    private let fillColor: Color

    private var resolvedFillColor: Color {
        if ratio > 1.0 { return AppTheme.Colors.error }
        if ratio >= 0.80 { return AppTheme.Colors.amber }
        return fillColor
    }

    init(ratio: Double,
         barHeight: CGFloat = 8,
         cornerRadius: CGFloat = 4,
         fillColor: Color = AppTheme.Colors.primaryContainer) {
        self.ratio = ratio
        self.barHeight = barHeight
        self.cornerRadius = cornerRadius
        self.fillColor = fillColor
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(AppTheme.Colors.surface3)
                    .frame(height: barHeight)
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(resolvedFillColor)
                    .frame(
                        width: min(CGFloat(ratio) * geometry.size.width, geometry.size.width),
                        height: barHeight
                    )
            }
        }
        .frame(height: barHeight)
        .animation(.easeInOut(duration: 0.3), value: ratio)
    }
}

// MARK: NordicPrimaryButton — 主按钮

struct NordicPrimaryButton: View {
    let title: String
    let systemImage: String?
    let isDisabled: Bool
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(_ title: String,
         systemImage: String? = nil,
         isDisabled: Bool = false,
         action: @escaping () -> Void) {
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
            .foregroundStyle(AppTheme.Colors.onPrimary)
            .background(isDisabled
                ? AppTheme.Colors.primary.opacity(0.4)
                : AppTheme.Colors.primary)
            .cornerRadius(AppTheme.CornerRadius.small)
        }
        .disabled(isDisabled)
    }
}

// MARK: NordicSecondaryButton — 次按钮

struct NordicSecondaryButton: View {
    let title: String
    let systemImage: String?
    let action: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    init(_ title: String,
         systemImage: String? = nil,
         action: @escaping () -> Void) {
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
                    .stroke(colorScheme == .dark ? AppTheme.Colors.outlineVariant : AppTheme.Colors.outline, lineWidth: 1)
            )
        }
    }
}

// MARK: CategoryCircleIcon — 分类圆圈图标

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

// MARK: NordicInputField — 输入卡片容器（聚焦底部色线）

struct NordicInputField: View {
    let placeholder: String
    @Binding var text: String
    @FocusState private var isFocused: Bool
    @Environment(\.colorScheme) private var colorScheme

    init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self._text = text
    }

    var body: some View {
        VStack(spacing: 0) {
            TextField(placeholder, text: $text, axis: .vertical)
                .focused($isFocused)
                .lineLimit(2...4)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.sm)
                .minimumScaleFactor(0.9)

            Rectangle()
                .fill(AppTheme.Colors.primary)
                .frame(height: isFocused ? 2 : 0)
                .animation(.easeInOut(duration: 0.25), value: isFocused)
        }
        .background(AppTheme.Colors.surface1)
        .cornerRadius(AppTheme.CornerRadius.medium)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                .stroke(
                    colorScheme == .dark ? AppTheme.Colors.outlineVariant : Color.clear,
                    lineWidth: 1
                )
        )
    }
}
