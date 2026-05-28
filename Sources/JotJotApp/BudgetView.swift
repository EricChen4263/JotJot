import JotJotCore
import SwiftUI

struct BudgetView: View {
    @EnvironmentObject private var store: LedgerAppStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var editingBudget: BudgetRecord?

    private var progress: [BudgetProgress] {
        BudgetService().progress(for: Date(), budgets: store.budgets, records: store.records)
    }

    var body: some View {
        ZStack {
            AppTheme.Colors.pageBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                    if progress.isEmpty {
                        emptyState
                    } else {
                        ForEach(progress) { item in
                            BudgetProgressCard(progress: item)
                                .onTapGesture {
                                    editingBudget = store.budgets.first { $0.id.uuidString == item.id }
                                }
                        }
                    }

                    createBudgetSection
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.bottom, AppTheme.Spacing.xl)
                .frame(maxWidth: 680, alignment: .leading)
            }
        }
        .navigationTitle("预算")
        .sheet(item: $editingBudget) { budget in
            BudgetEditorView(budget: budget) { updated in
                store.saveBudget(updated)
                editingBudget = nil
            }
        }
    }

    // MARK: - 空状态

    private var emptyState: some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                Text("设置本月总预算后，这里会显示使用进度。")
                    .font(.body)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                NordicPrimaryButton("设置总预算", systemImage: "plus") {
                    editingBudget = BudgetRecord(scope: .monthlyTotal, categoryID: nil, amount: 0)
                }
            }
        }
    }

    // MARK: - 创建预算区域

    private var createBudgetSection: some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            VStack(spacing: 0) {
                Button {
                    editingBudget = BudgetRecord(scope: .monthlyTotal, categoryID: nil, amount: 0)
                } label: {
                    HStack {
                        Image(systemName: "gauge.with.dots.needle.bottom.50percent")
                            .frame(width: 24)
                        Text("月度总预算")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                    }
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .padding(.vertical, AppTheme.Spacing.xs)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("创建月度总预算")

                Rectangle()
                    .fill(colorScheme == .dark ? AppTheme.Colors.outlineVariant : AppTheme.Colors.surface3)
                    .frame(height: 1)
                    .padding(.vertical, AppTheme.Spacing.xxs)

                Menu {
                    ForEach(LedgerCategory.allCases.filter { $0 != .other }) { category in
                        Button(category.displayName) {
                            editingBudget = BudgetRecord(scope: .monthlyCategory, categoryID: category.id, amount: 0)
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: "square.grid.2x2")
                            .frame(width: 24)
                        Text("分类预算")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                    }
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .padding(.vertical, AppTheme.Spacing.xs)
                }
                .accessibilityLabel("创建分类预算")
            }
        }
    }
}

// MARK: - BudgetProgressCard

struct BudgetProgressCard: View {
    let progress: BudgetProgress

    private var ratio: Double {
        Double(truncating: progress.ratio as NSNumber)
    }

    private var statusColor: Color {
        switch progress.status {
        case .unset: return AppTheme.Colors.textSecondary
        case .normal: return AppTheme.Colors.primary
        case .approaching: return AppTheme.Colors.amber
        case .exceeded: return AppTheme.Colors.error
        }
    }

    private var percentageText: String {
        let pct = Int((ratio * 100).rounded())
        return "\(pct)%"
    }

    var body: some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                // 标题行
                HStack {
                    Text(progress.title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                    Spacer()
                    statusCapsule
                }

                // 金额行
                HStack(alignment: .firstTextBaseline) {
                    Text("已用 ¥\(progress.used.jotJotCurrencyText)")
                        .font(.title2.monospacedDigit().weight(.semibold))
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                    Text("/ ¥\(progress.limit.jotJotCurrencyText)")
                        .font(.title2.monospacedDigit().weight(.semibold))
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                    Spacer()
                    Text(percentageText)
                        .font(.body.monospacedDigit())
                        .foregroundStyle(statusColor)
                }

                // 进度条
                NordicProgressBar(ratio: ratio, fillColor: AppTheme.Colors.primary)

                // 剩余/超出
                HStack {
                    if progress.remaining >= 0 {
                        Text("剩余 ¥\(progress.remaining.jotJotCurrencyText)")
                            .font(.footnote)
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                    } else {
                        Text("超出 ¥\((-progress.remaining).jotJotCurrencyText)")
                            .font(.footnote)
                            .foregroundStyle(AppTheme.Colors.error)
                    }
                    Spacer()
                    Text(progress.status.displayName)
                        .font(.caption)
                        .foregroundStyle(statusColor)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(progress.title)，已用 ¥\(progress.used.jotJotCurrencyText)，共 ¥\(progress.limit.jotJotCurrencyText)，使用率 \(percentageText)")
        }
    }

    @ViewBuilder
    private var statusCapsule: some View {
        if progress.status == .approaching {
            Text("接近预算")
                .font(.caption.weight(.medium))
                .padding(.horizontal, AppTheme.Spacing.xs)
                .padding(.vertical, AppTheme.Spacing.xxs)
                .foregroundStyle(AppTheme.Colors.amber)
                .background(AppTheme.Colors.amberContainer, in: Capsule())
                .accessibilityLabel("接近预算")
        }
        if progress.status == .exceeded {
            Text("已超出")
                .font(.caption.weight(.medium))
                .padding(.horizontal, AppTheme.Spacing.xs)
                .padding(.vertical, AppTheme.Spacing.xxs)
                .foregroundStyle(AppTheme.Colors.error)
                .background(AppTheme.Colors.error.opacity(0.12), in: Capsule())
                .accessibilityLabel("已超出")
        }
    }
}

// MARK: - BudgetEditorView

struct BudgetEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    let onSave: (BudgetRecord) -> Void

    @State private var budget: BudgetRecord
    @State private var amountText: String
    @State private var errorMessage: String?

    init(budget: BudgetRecord, onSave: @escaping (BudgetRecord) -> Void) {
        _budget = State(initialValue: budget)
        _amountText = State(initialValue: budget.amount == 0 ? "" : budget.amount.jotJotCurrencyText)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.pageBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.md) {
                        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
                            VStack(spacing: AppTheme.Spacing.sm) {
                                // 范围（只读）
                                HStack {
                                    Text("范围")
                                        .font(.subheadline)
                                        .foregroundStyle(AppTheme.Colors.textSecondary)
                                    Spacer()
                                    Text(title)
                                        .font(.subheadline)
                                        .foregroundStyle(AppTheme.Colors.textPrimary)
                                }

                                divider

                                // 预算金额
                                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                                    Text("预算金额")
                                        .font(.subheadline)
                                        .foregroundStyle(AppTheme.Colors.textSecondary)
                                    TextField("预算金额", text: $amountText)
                                        #if os(iOS)
                                        .keyboardType(.decimalPad)
                                        #endif
                                }

                                divider

                                // 启用开关
                                HStack {
                                    Text("启用")
                                        .font(.subheadline)
                                        .foregroundStyle(AppTheme.Colors.textPrimary)
                                    Spacer()
                                    Toggle("", isOn: $budget.isEnabled)
                                        .labelsHidden()
                                }
                            }
                        }

                        if let errorMessage {
                            Text(errorMessage)
                                .font(.callout)
                                .foregroundStyle(AppTheme.Colors.error)
                        }
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.top, AppTheme.Spacing.md)
                    .padding(.bottom, AppTheme.Spacing.xl)
                }
            }
            .navigationTitle("预算设置")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .font(.body.weight(.medium))
                        .foregroundStyle(AppTheme.Colors.primary)
                }
            }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(colorScheme == .dark ? AppTheme.Colors.outlineVariant : AppTheme.Colors.surface3)
            .frame(height: 1)
    }

    private var title: String {
        switch budget.scope {
        case .monthlyTotal:
            return "本月总预算"
        case .monthlyCategory:
            return LedgerCategory.category(for: budget.categoryID ?? "")?.displayName ?? "分类预算"
        }
    }

    private func save() {
        guard let amount = Decimal(string: amountText.replacingOccurrences(of: ",", with: "")), amount > 0 else {
            errorMessage = "请填写有效预算金额。"
            return
        }
        budget.amount = amount
        budget.updatedAt = Date()
        onSave(budget)
        dismiss()
    }
}
