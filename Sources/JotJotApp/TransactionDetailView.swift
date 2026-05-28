import JotJotCore
import SwiftUI

// MARK: - TransactionDetailView

struct TransactionDetailView: View {
    let record: TransactionRecord
    let onEdit: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    private var categoryName: String {
        (LedgerCategory.category(for: record.categoryID) ?? .other).displayName
    }

    var body: some View {
        ZStack {
            AppTheme.Colors.pageBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: AppTheme.Spacing.md) {
                    // 金额卡片
                    NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                            NordicAmountText(
                                amount: record.amount,
                                style: .largeTitle.monospacedDigit().weight(.semibold)
                            )

                            divider

                            detailRow(title: "分类", value: categoryName)
                            detailRow(title: "商户", value: record.merchant ?? "未填写")
                            detailRow(title: "日期") {
                                Text(record.transactionDate, style: .date)
                                    .foregroundStyle(AppTheme.Colors.textPrimary)
                            }
                            detailRow(title: "来源", value: record.source.displayName)
                        }
                    }

                    // 备注卡片
                    NordicCard(cornerRadius: AppTheme.CornerRadius.medium) {
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                            NordicSectionHeader(title: "备注")
                            Text(record.note ?? "无备注")
                                .foregroundStyle(AppTheme.Colors.textSecondary)
                        }
                    }

                    // 原始文本卡片
                    NordicCard(cornerRadius: AppTheme.CornerRadius.medium) {
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                            NordicSectionHeader(title: "原始文本")
                            Text(record.originalText ?? "无原始文本")
                                .font(.callout)
                                .foregroundStyle(AppTheme.Colors.textSecondary)
                        }
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.top, AppTheme.Spacing.md)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
        .navigationTitle("流水详情")
        .toolbar {
            Button {
                onEdit()
            } label: {
                Label("编辑", systemImage: "pencil")
                    .foregroundStyle(AppTheme.Colors.primary)
            }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(colorScheme == .dark ? AppTheme.Colors.outlineVariant : AppTheme.Colors.surface3)
            .frame(height: 1)
    }

    @ViewBuilder
    private func detailRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(AppTheme.Colors.textSecondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .foregroundStyle(AppTheme.Colors.textPrimary)
        }
    }

    @ViewBuilder
    private func detailRow(title: String, @ViewBuilder value: () -> some View) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(AppTheme.Colors.textSecondary)
            Spacer()
            value()
        }
    }
}

// MARK: - TransactionEditorView

struct TransactionEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    let onSave: (TransactionRecord) throws -> Void

    @State private var record: TransactionRecord
    @State private var amountText: String
    @State private var category: LedgerCategory
    @State private var errorMessage: String?

    init(record: TransactionRecord, onSave: @escaping (TransactionRecord) throws -> Void) {
        _record = State(initialValue: record)
        _amountText = State(initialValue: record.amount.jotJotCurrencyText)
        _category = State(initialValue: LedgerCategory.category(for: record.categoryID) ?? .other)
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
                                editorRow(title: "金额", systemImage: "yensign.circle") {
                                    TextField("金额", text: $amountText)
                                        #if os(iOS)
                                        .keyboardType(.decimalPad)
                                        #endif
                                }

                                divider

                                editorRow(title: "分类", systemImage: category.systemImage) {
                                    Picker("分类", selection: $category) {
                                        ForEach(LedgerCategory.allCases) { category in
                                            Label(category.displayName, systemImage: category.systemImage).tag(category)
                                        }
                                    }
                                }

                                divider

                                editorRow(title: "商户", systemImage: "storefront") {
                                    TextField("商户", text: stringBinding($record.merchant))
                                }

                                divider

                                editorRow(title: "日期", systemImage: "calendar") {
                                    DatePicker("", selection: $record.transactionDate, displayedComponents: .date)
                                        .labelsHidden()
                                }

                                divider

                                editorRow(title: "备注", systemImage: "note.text") {
                                    TextField("备注", text: stringBinding($record.note), axis: .vertical)
                                }
                            }
                        }

                        if let errorMessage {
                            Text(errorMessage)
                                .font(.callout)
                                .foregroundStyle(AppTheme.Colors.error)
                        }

                        actionButtonsCard
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.top, AppTheme.Spacing.md)
                    .padding(.bottom, AppTheme.Spacing.xl)
                }
            }
            .navigationTitle("编辑流水")
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(colorScheme == .dark ? AppTheme.Colors.outlineVariant : AppTheme.Colors.surface3)
            .frame(height: 1)
    }

    private var actionButtonsCard: some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            HStack(spacing: AppTheme.Spacing.sm) {
                NordicSecondaryButton("取消") { dismiss() }
                NordicPrimaryButton("保存") { save() }
            }
        }
    }

    @ViewBuilder
    private func editorRow(
        title: String,
        systemImage: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Label(title, systemImage: systemImage)
                .font(.subheadline)
                .foregroundStyle(AppTheme.Colors.textPrimary)
                .frame(width: 72, alignment: .leading)
            content()
        }
    }

    private func save() {
        guard let amount = Decimal(string: amountText.replacingOccurrences(of: ",", with: "")), amount > 0 else {
            errorMessage = "请填写有效金额。"
            return
        }
        record.amount = amount
        record.categoryID = category.id
        do {
            try onSave(record)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private func stringBinding(_ source: Binding<String?>) -> Binding<String> {
    Binding<String>(
        get: { source.wrappedValue ?? "" },
        set: { source.wrappedValue = $0.isEmpty ? nil : $0 }
    )
}
