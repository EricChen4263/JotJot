import JotJotCore
import JotJotIntents
import SwiftUI

struct HomeView: View {
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var store: LedgerAppStore
    @State private var input = ""
    @State private var parsedEntry: ParsedLedgerEntry?
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            AppTheme.Colors.pageBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                    titleSection

                    inputCard

                    buttonRow

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.callout)
                            .foregroundStyle(AppTheme.Colors.error)
                            .accessibilityLabel("错误：\(errorMessage)")
                    }

                    if let lastMessage = store.lastMessage {
                        Text(lastMessage)
                            .font(.callout)
                            .foregroundStyle(AppTheme.Colors.primary)
                    }

                    monthSnapshotSection

                    privacySection
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .frame(maxWidth: 680, alignment: .leading)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .sheet(item: $parsedEntry) { parsed in
            ConfirmEntryView(parsed: parsed) { edited in
                try store.save(parsed: edited)
                input = ""
                parsedEntry = nil
            }
        }
        .onAppear {
            consumePendingIntentText()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                consumePendingIntentText()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: AppIntentHandoffCenter.pendingTextDidChangeNotification)) { _ in
            consumePendingIntentText()
        }
        .task {
            consumePendingIntentText()
        }
    }

    // MARK: - 标题区域

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text("JotJot")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(AppTheme.Colors.primary)
            Text("一句话记录支出，外部文本由你主动提交。")
                .font(.subheadline)
                .foregroundStyle(AppTheme.Colors.textSecondary)
        }
    }

    // MARK: - 输入卡片

    private var inputCard: some View {
        NordicInputField("午饭 36", text: $input)
            .accessibilityLabel("快速记账输入")
    }

    // MARK: - 按钮区域

    private var buttonRow: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            NordicPrimaryButton(
                "解析",
                systemImage: "text.magnifyingglass",
                isDisabled: input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ) {
                submit()
            }
            NordicSecondaryButton("清空", systemImage: "xmark") {
                input = ""
                parsedEntry = nil
                errorMessage = nil
            }
        }
    }

    // MARK: - 本月摘要

    private var monthSnapshotSection: some View {
        let summary = StatisticsService().monthlySummary(for: Date(), records: store.records)
        let transactionCount = summary.categorySummaries.reduce(0) { $0 + $1.count }
        return NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                NordicSectionHeader(title: "本月")
                NordicAmountText(
                    amount: summary.total,
                    style: .title.monospacedDigit().weight(.bold)
                )
                Text("共 \(transactionCount) 笔")
                    .font(.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                ForEach(summary.categorySummaries.prefix(3)) { item in
                    HStack {
                        Label(item.category.displayName,
                              systemImage: item.category.systemImage)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                        Spacer()
                        Text("¥\(item.amount.jotJotCurrencyText)")
                            .font(.body.monospacedDigit())
                            .foregroundStyle(AppTheme.Colors.textPrimary)
                    }
                }
                if summary.categorySummaries.isEmpty {
                    Text("还没有流水。保存第一笔后，这里会出现轻摘要。")
                        .font(.callout)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                }
            }
        }
    }

    // MARK: - 外部入口说明

    private var privacySection: some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.medium) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                NordicSectionHeader(title: "外部入口")
                Text("JotJot 不会后台静默读取第三方银行或支付通知。剪贴板、分享、Siri 和快捷指令入口都需要你主动触发。")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - 业务逻辑（完全不动）

    private func submit() {
        let parsed = store.parse(input)
        if parsed.status == .needsAmount {
            errorMessage = "未识别金额，请补充金额。"
        } else {
            errorMessage = nil
        }
        parsedEntry = parsed
    }

    private func consumePendingIntentText() {
        guard let pending = AppIntentHandoffCenter.shared.consumePendingText() else { return }
        input = pending.text
        let parsed = store.parse(pending.text, source: pending.source)
        errorMessage = parsed.status == .needsAmount ? "未识别金额，请补充金额。" : nil
        parsedEntry = parsed
    }
}
