import JotJotCore
import SwiftUI

struct TransactionListView: View {
    @EnvironmentObject private var store: LedgerAppStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var searchText = ""
    @State private var selectedCategory: LedgerCategory?
    @State private var selectedMonth: Date
    @State private var editingRecord: TransactionRecord?

    init(initialMonth: Date = Date()) {
        _selectedMonth = State(initialValue: Self.monthStart(for: initialMonth))
    }

    // MARK: - 数据筛选

    private var filteredRecords: [TransactionRecord] {
        let monthlyRecords = StatisticsService().recordsForMonth(containing: selectedMonth, records: store.records)
        return monthlyRecords.filter { record in
            let categoryMatch = selectedCategory == nil || record.categoryID == selectedCategory?.id
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let searchMatch = query.isEmpty
                || (record.merchant ?? "").localizedCaseInsensitiveContains(query)
                || (record.note ?? "").localizedCaseInsensitiveContains(query)
                || record.amount.jotJotCurrencyText.contains(query)
            return categoryMatch && searchMatch
        }
    }

    private var groupedRecords: [(title: String, records: [TransactionRecord])] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today) ?? today

        let sorted = filteredRecords.sorted { $0.transactionDate > $1.transactionDate }
        let grouped = Dictionary(grouping: sorted) { record -> String in
            let day = calendar.startOfDay(for: record.transactionDate)
            if day == today { return "今天" }
            if day == yesterday { return "昨天" }
            return Self.dateFormatter.string(from: record.transactionDate)
        }

        // 按日期降序排序
        return grouped.map { (title: $0.key, records: $0.value) }
            .sorted { (first: (title: String, records: [TransactionRecord]),
                       second: (title: String, records: [TransactionRecord])) -> Bool in
                // "今天" 和 "昨天" 始终在最前面
                if first.title == "今天" { return true }
                if second.title == "今天" { return false }
                if first.title == "昨天" { return true }
                if second.title == "昨天" { return false }
                return first.title > second.title
            }
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            AppTheme.Colors.pageBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                    monthSelector

                    categoryChips

                    if filteredRecords.isEmpty {
                        emptyState
                    } else {
                        ForEach(groupedRecords, id: \.title) { group in
                            dateGroupSection(title: group.title, records: group.records)
                        }
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
        .navigationTitle("流水")
        .searchable(text: $searchText, prompt: "搜索商户、备注或金额")
        .sheet(item: $editingRecord) { record in
            TransactionEditorView(record: record) { updated in
                try store.update(updated)
                editingRecord = nil
            }
        }
    }

    // MARK: - 月份选择器

    private var monthSelector: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Button {
                moveMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppTheme.Colors.primary)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("上个月")

            Menu {
                ForEach(monthMenuOptions, id: \.self) { month in
                    Button(monthText(for: month)) {
                        selectedMonth = month
                    }
                }
            } label: {
                HStack(spacing: AppTheme.Spacing.xxs) {
                    Image(systemName: "calendar")
                    Text(monthTitle)
                        .font(.headline)
                }
                .foregroundStyle(AppTheme.Colors.textPrimary)
            }
            .accessibilityLabel("选择月份，当前 \(monthTitle)")

            Button {
                moveMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.body.weight(.medium))
                    .foregroundStyle(AppTheme.Colors.primary)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("下个月")
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 分类 Chips

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.xs) {
                NordicChip("全部", isSelected: selectedCategory == nil) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedCategory = nil
                    }
                }
                ForEach(LedgerCategory.allCases) { category in
                    NordicChip(
                        category.displayName,
                        systemImage: category.systemImage,
                        isSelected: selectedCategory == category
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedCategory = category
                        }
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.xxs)
        }
    }

    // MARK: - 日期分组卡片

    private func dateGroupSection(title: String, records: [TransactionRecord]) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.Colors.textPrimary)
                .padding(.horizontal, AppTheme.Spacing.xxs)

            NordicCard(cornerRadius: AppTheme.CornerRadius.medium, padding: 0) {
                VStack(spacing: 0) {
                    ForEach(Array(records.enumerated()), id: \.element.id) { index, record in
                        if index > 0 {
                            Rectangle()
                                .fill(colorScheme == .dark ? AppTheme.Colors.outlineVariant : AppTheme.Colors.surface3)
                                .frame(height: 1)
                                .padding(.horizontal, AppTheme.Spacing.md)
                        }

                        NavigationLink {
                            TransactionDetailView(record: record) {
                                editingRecord = record
                            }
                        } label: {
                            NordicTransactionRow(record: record)
                                .padding(.horizontal, AppTheme.Spacing.md)
                                .padding(.vertical, AppTheme.Spacing.sm)
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                store.delete(record)
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                            Button {
                                editingRecord = record
                            } label: {
                                Label("编辑", systemImage: "pencil")
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - 空状态

    private var emptyState: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Text(store.records.isEmpty
                ? "还没有流水记录"
                : "这个月份暂无符合条件的流水")
                .font(.body)
                .foregroundStyle(AppTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.Spacing.xl)
    }

    // MARK: - 工具方法（完全不动）

    private var monthTitle: String {
        monthText(for: selectedMonth)
    }

    private var monthMenuOptions: [Date] {
        let current = Self.monthStart(for: Date())
        return (0..<18).compactMap { offset in
            Calendar(identifier: .gregorian).date(byAdding: .month, value: -offset, to: current)
        }
    }

    private func moveMonth(by value: Int) {
        selectedMonth = Self.monthStart(
            for: Calendar(identifier: .gregorian).date(byAdding: .month, value: value, to: selectedMonth) ?? selectedMonth
        )
    }

    private func monthText(for date: Date) -> String {
        Self.monthFormatter.string(from: date)
    }

    private static func monthStart(for date: Date) -> Date {
        Calendar(identifier: .gregorian).dateInterval(of: .month, for: date)?.start ?? date
    }

    private static let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter
    }()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateStyle = .medium
        return formatter
    }()
}

// MARK: - Nordic 交易行

struct NordicTransactionRow: View {
    let record: TransactionRecord

    private var category: LedgerCategory {
        LedgerCategory.category(for: record.categoryID) ?? .other
    }

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            CategoryCircleIcon(category: category)

            VStack(alignment: .leading, spacing: 2) {
                Text(record.merchant ?? record.note ?? "未命名支出")
                    .font(.body)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                Text(record.source.displayName)
                    .font(.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("¥\(record.amount.jotJotCurrencyText)")
                    .font(.body.monospacedDigit().weight(.medium))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                Text(category.displayName)
                    .font(.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(record.merchant ?? "未命名支出")，\(category.displayName)，支出 ¥\(record.amount.jotJotCurrencyText)，来源 \(record.source.displayName)")
    }
}
