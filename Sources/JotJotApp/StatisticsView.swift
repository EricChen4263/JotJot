import JotJotCore
import SwiftUI

struct StatisticsView: View {
    @EnvironmentObject private var store: LedgerAppStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var scope: Scope = .month
    @State private var selectedCategory: LedgerCategory?
    @State private var selectedTrendMonth: TrendMonthSelection?

    private enum Scope: String, CaseIterable, Identifiable {
        case month = "月度"
        case year = "年度"
        var id: String { rawValue }

        var statisticsScope: StatisticsScope {
            switch self {
            case .month: .month
            case .year: .year
            }
        }
    }

    var body: some View {
        ZStack {
            AppTheme.Colors.pageBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                    scopePicker

                    let summary = scope == .month
                        ? StatisticsService().monthlySummary(for: Date(), records: store.records)
                        : StatisticsService().yearlySummary(for: Date(), records: store.records)

                    totalAmountSection(summary: summary)

                    categoryRankingSection(summary: summary)

                    if let selected = selectedCategory ?? summary.categorySummaries.first?.category {
                        categoryDetailSection(for: selected, scope: scope.statisticsScope)
                    }

                    if scope == .year {
                        yearlyTrendSection(summary: summary)
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
        .navigationTitle("统计")
        .sheet(item: $selectedTrendMonth) { selection in
            NavigationStack {
                TransactionListView(initialMonth: selection.date)
                    .environmentObject(store)
            }
        }
    }

    // MARK: - 自定义分段控件

    private var scopePicker: some View {
        HStack(spacing: 0) {
            ForEach(Scope.allCases) { scopeOption in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        scope = scopeOption
                    }
                } label: {
                    Text(scopeOption.rawValue)
                        .font(.subheadline.weight(scope == scopeOption ? .medium : .regular))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.xs)
                        .background(
                            Group {
                                if scope == scopeOption {
                                    AppTheme.Colors.primaryContainer
                                } else {
                                    Color.clear
                                }
                            }
                        )
                        .foregroundStyle(
                            scope == scopeOption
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

    // MARK: - 总支出区域

    private func totalAmountSection(summary: SpendingSummary) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xxs) {
            Text(scope == .month ? "本月总支出" : "本年总支出")
                .font(.subheadline)
                .foregroundStyle(AppTheme.Colors.textSecondary)
            NordicAmountText(
                amount: summary.total,
                style: .largeTitle.monospacedDigit().weight(.bold)
            )
            if scope == .month, summary.previousPeriodTotal > 0 {
                Text("较上月 \(deltaText(current: summary.total, previous: summary.previousPeriodTotal))")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }
        }
    }

    // MARK: - 分类排行卡片

    private func categoryRankingSection(summary: SpendingSummary) -> some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                if summary.categorySummaries.isEmpty {
                    Text("暂无统计数据")
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                }

                ForEach(summary.categorySummaries) { item in
                    let isSelected = selectedCategory == item.category

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedCategory = item.category
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.xxs) {
                            HStack {
                                Label(item.category.displayName,
                                      systemImage: item.category.systemImage)
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.Colors.primary)
                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.Colors.primary)
                                        .accessibilityHidden(true)
                                }
                                Spacer()
                                Text("¥\(item.amount.jotJotCurrencyText)")
                                    .font(.body.monospacedDigit())
                                    .foregroundStyle(AppTheme.Colors.textPrimary)
                            }
                            .padding(.bottom, AppTheme.Spacing.xxs)

                            NordicProgressBar(
                                ratio: Double(truncating: item.share as NSNumber),
                                barHeight: 6,
                                cornerRadius: 3
                            )
                            .padding(.bottom, AppTheme.Spacing.xxs)

                            Text("\(item.count) 笔，占比 \(percentText(item.share))")
                                .font(.caption)
                                .foregroundStyle(AppTheme.Colors.textSecondary)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("选择\(item.category.displayName)分类，金额 \(item.amount.jotJotCurrencyText) 元，\(item.count) 笔")
                }
            }
        }
    }

    // MARK: - 分类详情卡片

    @ViewBuilder
    private func categoryDetailSection(for category: LedgerCategory, scope: StatisticsScope) -> some View {
        let detail = StatisticsService().categoryDetail(for: category, date: Date(), scope: scope, records: store.records)

        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                Text("\(category.displayName)详情")
                    .font(.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                // 指标行
                HStack {
                    detailMetric(
                        title: scope == .month ? "本月金额" : "本年金额",
                        value: "¥\(detail.amount.jotJotCurrencyText)"
                    )
                    detailMetric(title: "笔数", value: "\(detail.count)")
                    detailMetric(
                        title: scope == .month ? "上月" : "上年",
                        value: "¥\(detail.previousPeriodAmount.jotJotCurrencyText)"
                    )
                }

                divider

                // 趋势
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    Text(scope == .month ? "本月趋势" : "年度趋势")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.Colors.textSecondary)

                    let trendItems = detail.monthlyTrend.filter { $0.amount > 0 }
                    if trendItems.isEmpty {
                        Text("暂无趋势数据")
                            .font(.callout)
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                    } else {
                        ForEach(trendItems.prefix(scope == .month ? 6 : 12)) { item in
                            HStack {
                                Text(scope == .month ? "\(item.month)日" : "\(item.month)月")
                                    .frame(width: 44, alignment: .leading)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.Colors.textSecondary)
                                NordicProgressBar(
                                    ratio: trendRatio(item.amount, max: trendItems.map(\.amount).max() ?? 0),
                                    barHeight: 6,
                                    cornerRadius: 3
                                )
                                Text("¥\(item.amount.jotJotCurrencyText)")
                                    .font(.caption.monospacedDigit())
                                    .frame(width: 72, alignment: .trailing)
                                    .foregroundStyle(AppTheme.Colors.textPrimary)
                            }
                        }
                    }
                }

                divider

                // 主要商户
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    Text("主要商户")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.Colors.textSecondary)

                    if detail.topMerchants.isEmpty {
                        Text("暂无商户数据")
                            .font(.callout)
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                    } else {
                        ForEach(detail.topMerchants.prefix(3)) { merchant in
                            HStack {
                                Text(merchant.name)
                                    .foregroundStyle(AppTheme.Colors.textPrimary)
                                Spacer()
                                Text("\(merchant.count) 笔")
                                    .foregroundStyle(AppTheme.Colors.textSecondary)
                                Text("¥\(merchant.amount.jotJotCurrencyText)")
                                    .font(.body.monospacedDigit())
                                    .foregroundStyle(AppTheme.Colors.textPrimary)
                            }
                            .font(.subheadline)
                        }
                    }
                }
            }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(colorScheme == .dark ? AppTheme.Colors.outlineVariant : AppTheme.Colors.surface3)
            .frame(height: 1)
    }

    // MARK: - 年度趋势

    private func yearlyTrendSection(summary: SpendingSummary) -> some View {
        NordicCard(cornerRadius: AppTheme.CornerRadius.large) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                Text("月度趋势")
                    .font(.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                ForEach(summary.monthlyTrend) { month in
                    Button {
                        selectedTrendMonth = TrendMonthSelection(date: dateForYearMonth(month.month))
                    } label: {
                        HStack {
                            Text("\(month.month)月")
                                .frame(width: 44, alignment: .leading)
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.Colors.textPrimary)
                            NordicProgressBar(
                                ratio: trendRatio(month.amount, max: summary.monthlyTrend.map(\.amount).max() ?? 0),
                                barHeight: 6,
                                cornerRadius: 3
                            )
                            Text("¥\(month.amount.jotJotCurrencyText)")
                                .font(.caption.monospacedDigit())
                                .frame(width: 72, alignment: .trailing)
                                .foregroundStyle(AppTheme.Colors.textPrimary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(AppTheme.Colors.textSecondary)
                                .accessibilityHidden(true)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("查看\(month.month)月流水，金额 \(month.amount.jotJotCurrencyText) 元")
                }
            }
        }
    }

    // MARK: - 辅助函数

    private func detailMetric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xxs) {
            Text(title)
                .font(.caption)
                .foregroundStyle(AppTheme.Colors.textSecondary)
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundStyle(AppTheme.Colors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func deltaText(current: Decimal, previous: Decimal) -> String {
        guard previous > 0 else { return "0%" }
        let delta = (current - previous) / previous
        return "\(delta >= 0 ? "+" : "")\(percentText(delta))"
    }

    private func percentText(_ value: Decimal) -> String {
        let number = (value * 100) as NSDecimalNumber
        return "\(number.rounding(accordingToBehavior: nil).intValue)%"
    }

    private func trendRatio(_ amount: Decimal, max: Decimal) -> Double {
        guard max > 0 else { return 0 }
        return Double(truncating: (amount / max) as NSNumber)
    }

    private func dateForYearMonth(_ month: Int) -> Date {
        let calendar = Calendar(identifier: .gregorian)
        let year = calendar.component(.year, from: Date())
        return DateComponents(calendar: calendar, year: year, month: month, day: 1).date ?? Date()
    }
}

private struct TrendMonthSelection: Identifiable {
    let id = UUID()
    let date: Date
}
