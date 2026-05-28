import JotJotCore
import SwiftUI

struct ConfirmEntryView: View, Identifiable {
    let id = UUID()
    let onSave: (ParsedLedgerEntry) throws -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var amountText: String
    @State private var category: LedgerCategory
    @State private var merchant: String
    @State private var date: Date
    @State private var note: String
    @State private var showsOriginalText = false
    @State private var errorMessage: String?

    private let original: ParsedLedgerEntry

    init(parsed: ParsedLedgerEntry, onSave: @escaping (ParsedLedgerEntry) throws -> Void) {
        original = parsed
        self.onSave = onSave
        _amountText = State(initialValue: parsed.amount?.jotJotCurrencyText ?? "")
        _category = State(initialValue: parsed.category)
        _merchant = State(initialValue: parsed.merchant ?? "")
        _date = State(initialValue: parsed.transactionDate)
        _note = State(initialValue: parsed.note ?? "")
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.pageBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.md) {
                        summaryCard

                        editableFieldsCard

                        originalTextCard

                        actionButtonsCard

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
            .navigationTitle("确认记账")
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - 摘要卡片

    private var summaryCard: some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                HStack(alignment: .firstTextBaseline) {
                    Text(summaryAmountText)
                        .font(.largeTitle.monospacedDigit().weight(.semibold))
                        .foregroundStyle(AppTheme.Colors.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer()
                    Label(category.displayName, systemImage: category.systemImage)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                }
                summaryLine(systemImage: "storefront", title: "商户/备注", value: merchantSummary)
                summaryLine(systemImage: "calendar", title: "日期",
                            value: date.formatted(date: .abbreviated, time: .omitted))
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("解析摘要，金额 \(summaryAmountText)，分类 \(category.displayName)，商户或备注 \(merchantSummary)，日期 \(date.formatted(date: .abbreviated, time: .omitted))")
        }
    }

    // MARK: - 可编辑字段卡片

    private var editableFieldsCard: some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            VStack(spacing: AppTheme.Spacing.sm) {
                NordicSectionHeader(title: "可编辑字段")

                fieldRow(title: "金额", systemImage: "yensign.circle", needsReview: needsAmountReview) {
                    TextField("金额", text: $amountText)
                        #if os(iOS)
                        .keyboardType(.decimalPad)
                        #endif
                        .accessibilityLabel("金额，可编辑")
                        .accessibilityHint(needsAmountReview ? "请核对识别金额后保存" : "可修改本笔支出金额")
                }

                divider

                fieldRow(title: "分类", systemImage: category.systemImage, needsReview: needsCategoryReview) {
                    Picker("分类", selection: $category) {
                        ForEach(LedgerCategory.allCases) { category in
                            Label(category.displayName, systemImage: category.systemImage).tag(category)
                        }
                    }
                    .accessibilityLabel("分类，可编辑")
                    .accessibilityHint(needsCategoryReview ? "当前分类置信度较低，建议确认" : "可修改本笔支出分类")
                }

                divider

                fieldRow(title: "商户/备注", systemImage: "storefront", needsReview: needsMerchantReview) {
                    TextField("商户/备注", text: $merchant)
                        .accessibilityLabel("商户或备注，可编辑")
                        .accessibilityHint(needsMerchantReview ? "未稳定识别商户，建议确认" : "可修改商户或主要备注")
                }

                divider

                fieldRow(title: "日期", systemImage: "calendar", needsReview: needsDateReview) {
                    DatePicker("", selection: $date, displayedComponents: .date)
                        .accessibilityLabel("日期，可编辑")
                        .accessibilityHint(needsDateReview ? "请核对交易日期" : "可修改交易日期")
                }

                divider

                fieldRow(title: "备注", systemImage: "note.text", needsReview: false) {
                    TextField("备注", text: $note, axis: .vertical)
                        .accessibilityLabel("备注，可编辑")
                        .accessibilityHint("可补充或删除本笔流水备注")
                }

                labeledField(title: "来源", value: original.source.displayName)
            }
        }
    }

    // MARK: - 原始文本卡片

    private var originalTextCard: some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.medium) {
            DisclosureGroup("原始文本", isExpanded: $showsOriginalText) {
                Text(original.originalText.isEmpty ? "无原始文本" : original.originalText)
                    .font(.callout)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .textSelection(.enabled)
                    .accessibilityLabel("原始文本")
            }
            .accessibilityHint("默认折叠，展开后可核对外部提交的原文")
        }
    }

    // MARK: - 操作按钮卡片

    private var actionButtonsCard: some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            HStack(spacing: AppTheme.Spacing.sm) {
                NordicSecondaryButton("取消") { dismiss() }
                NordicPrimaryButton("保存") { save() }
            }
        }
    }

    // MARK: - 辅助视图

    private var divider: some View {
        Rectangle()
            .fill(colorScheme == .dark ? AppTheme.Colors.outlineVariant : AppTheme.Colors.surface3)
            .frame(height: 1)
    }

    @ViewBuilder
    private func summaryLine(systemImage: String, title: String, value: String) -> some View {
        HStack(spacing: AppTheme.Spacing.xs) {
            Image(systemName: systemImage)
                .foregroundStyle(AppTheme.Colors.secondary)
                .frame(width: 18)
            Text(title)
                .foregroundStyle(AppTheme.Colors.textSecondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(AppTheme.Colors.textPrimary)
        }
        .font(.subheadline)
    }

    @ViewBuilder
    private func fieldRow(
        title: String,
        systemImage: String,
        needsReview: Bool,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            HStack(spacing: AppTheme.Spacing.xs) {
                Label(title, systemImage: systemImage)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                if needsReview {
                    Text("建议确认")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.Colors.amber)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(AppTheme.Colors.amberContainer, in: Capsule())
                }
            }
            content()
        }
    }

    @ViewBuilder
    private func labeledField(title: String, value: String) -> some View {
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

    // MARK: - 计算属性

    private var summaryAmountText: String {
        guard let amount = Decimal(string: amountText.replacingOccurrences(of: ",", with: "")), amount > 0 else {
            return "待补充"
        }
        return "¥\(amount.jotJotCurrencyText)"
    }

    private var merchantSummary: String {
        let merchantText = merchant.trimmingCharacters(in: .whitespacesAndNewlines)
        let noteText = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if !merchantText.isEmpty { return merchantText }
        if !noteText.isEmpty { return noteText }
        return "未命名"
    }

    private var needsAmountReview: Bool {
        original.amount == nil || original.candidateAmounts.count > 1 || original.status == .needsAmount
    }

    private var needsCategoryReview: Bool {
        original.category == .other || original.categoryConfidence < 0.65
    }

    private var needsMerchantReview: Bool {
        original.merchant?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false
    }

    private var needsDateReview: Bool {
        original.status != .complete && original.confidence < 0.78
    }

    // MARK: - 保存逻辑（完全不动）

    private func save() {
        guard let amount = Decimal(string: amountText.replacingOccurrences(of: ",", with: "")), amount > 0 else {
            errorMessage = "请补充有效金额。"
            return
        }
        var edited = original
        edited.amount = amount
        edited.categoryID = category.id
        edited.merchant = merchant.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : merchant
        edited.transactionDate = date
        edited.note = note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : note
        edited.status = .complete
        do {
            try onSave(edited)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

extension ParsedLedgerEntry: Identifiable {
    public var id: String {
        "\(originalText)-\(source.rawValue)-\(transactionDate.timeIntervalSince1970)"
    }
}
