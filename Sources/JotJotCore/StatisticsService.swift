import Foundation

public struct CategorySummary: Identifiable, Equatable, Sendable {
    public var id: String { category.id }
    public var category: LedgerCategory
    public var amount: Decimal
    public var count: Int
    public var share: Decimal
}

public struct MonthlyAmount: Identifiable, Equatable, Sendable {
    public var id: Int { month }
    public var month: Int
    public var amount: Decimal
}

public struct SpendingSummary: Equatable, Sendable {
    public var total: Decimal
    public var categorySummaries: [CategorySummary]
    public var monthlyTrend: [MonthlyAmount]
    public var previousPeriodTotal: Decimal
}

public enum StatisticsScope: String, Codable, Sendable {
    case month
    case year
}

public struct MerchantSummary: Identifiable, Equatable, Sendable {
    public var id: String { name }
    public var name: String
    public var amount: Decimal
    public var count: Int
}

public struct CategoryDetailSummary: Equatable, Sendable {
    public var category: LedgerCategory
    public var amount: Decimal
    public var count: Int
    public var previousPeriodAmount: Decimal
    public var monthlyTrend: [MonthlyAmount]
    public var topMerchants: [MerchantSummary]
}

public struct StatisticsService: Sendable {
    private let calendar: Calendar

    public init(calendar: Calendar = Calendar(identifier: .gregorian)) {
        self.calendar = calendar
    }

    public func monthlySummary(for date: Date, records: [TransactionRecord]) -> SpendingSummary {
        let interval = calendar.dateInterval(of: .month, for: date)!
        let previousDate = calendar.date(byAdding: .month, value: -1, to: date) ?? date
        let previousInterval = calendar.dateInterval(of: .month, for: previousDate)!
        let current = expenseRecords(records, in: interval)
        let previous = expenseRecords(records, in: previousInterval)
        return SpendingSummary(
            total: current.totalAmount,
            categorySummaries: categorySummaries(for: current),
            monthlyTrend: [],
            previousPeriodTotal: previous.totalAmount
        )
    }

    public func recordsForMonth(containing date: Date, records: [TransactionRecord]) -> [TransactionRecord] {
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return [] }
        return expenseRecords(records, in: interval)
            .sorted {
                if $0.transactionDate == $1.transactionDate { return $0.createdAt > $1.createdAt }
                return $0.transactionDate > $1.transactionDate
            }
    }

    public func yearlySummary(for date: Date, records: [TransactionRecord]) -> SpendingSummary {
        let interval = calendar.dateInterval(of: .year, for: date)!
        let current = expenseRecords(records, in: interval)
        let trend = (1...12).map { month in
            MonthlyAmount(
                month: month,
                amount: current
                    .filter { calendar.component(.month, from: $0.transactionDate) == month }
                    .totalAmount
            )
        }
        return SpendingSummary(
            total: current.totalAmount,
            categorySummaries: categorySummaries(for: current),
            monthlyTrend: trend,
            previousPeriodTotal: 0
        )
    }

    public func categoryDetail(
        for category: LedgerCategory,
        date: Date,
        scope: StatisticsScope,
        records: [TransactionRecord]
    ) -> CategoryDetailSummary {
        let interval = scope == .month
            ? calendar.dateInterval(of: .month, for: date)!
            : calendar.dateInterval(of: .year, for: date)!
        let previousDate = scope == .month
            ? calendar.date(byAdding: .month, value: -1, to: date) ?? date
            : calendar.date(byAdding: .year, value: -1, to: date) ?? date
        let previousInterval = scope == .month
            ? calendar.dateInterval(of: .month, for: previousDate)!
            : calendar.dateInterval(of: .year, for: previousDate)!

        let current = expenseRecords(records, in: interval).filter { $0.categoryID == category.id }
        let previous = expenseRecords(records, in: previousInterval).filter { $0.categoryID == category.id }
        let trend = categoryTrend(for: category, date: date, scope: scope, records: records)
        let merchants = topMerchants(for: current)

        return CategoryDetailSummary(
            category: category,
            amount: current.totalAmount,
            count: current.count,
            previousPeriodAmount: previous.totalAmount,
            monthlyTrend: trend,
            topMerchants: merchants
        )
    }

    private func expenseRecords(_ records: [TransactionRecord], in interval: DateInterval) -> [TransactionRecord] {
        records.filter { record in
            record.kind == .expense && interval.contains(record.transactionDate)
        }
    }

    private func categorySummaries(for records: [TransactionRecord]) -> [CategorySummary] {
        let total = records.totalAmount
        let grouped = Dictionary(grouping: records) { $0.categoryID }
        return grouped.compactMap { categoryID, records in
            guard let category = LedgerCategory.category(for: categoryID) else { return nil }
            let amount = records.totalAmount
            let share = total > 0 ? amount / total : 0
            return CategorySummary(category: category, amount: amount, count: records.count, share: share)
        }
        .sorted {
            if $0.amount == $1.amount { return $0.category.displayName < $1.category.displayName }
            return $0.amount > $1.amount
        }
    }

    private func categoryTrend(
        for category: LedgerCategory,
        date: Date,
        scope: StatisticsScope,
        records: [TransactionRecord]
    ) -> [MonthlyAmount] {
        switch scope {
        case .month:
            let currentMonth = calendar.component(.month, from: date)
            let currentYear = calendar.component(.year, from: date)
            return (1...calendar.component(.day, from: date)).map { day in
                let dayDate = DateComponents(calendar: calendar, year: currentYear, month: currentMonth, day: day).date ?? date
                let interval = calendar.dateInterval(of: .day, for: dayDate) ?? DateInterval(start: dayDate, duration: 86_400)
                let amount = expenseRecords(records, in: interval)
                    .filter { $0.categoryID == category.id }
                    .totalAmount
                return MonthlyAmount(month: day, amount: amount)
            }
        case .year:
            guard let interval = calendar.dateInterval(of: .year, for: date) else { return [] }
            let current = expenseRecords(records, in: interval).filter { $0.categoryID == category.id }
            return (1...12).map { month in
                MonthlyAmount(
                    month: month,
                    amount: current
                        .filter { calendar.component(.month, from: $0.transactionDate) == month }
                        .totalAmount
                )
            }
        }
    }

    private func topMerchants(for records: [TransactionRecord]) -> [MerchantSummary] {
        let grouped = Dictionary(grouping: records) { record in
            let name = record.merchant?.trimmingCharacters(in: .whitespacesAndNewlines)
            return name?.isEmpty == false ? name! : "未命名"
        }
        return grouped.map { name, records in
            MerchantSummary(name: name, amount: records.totalAmount, count: records.count)
        }
        .sorted {
            if $0.amount == $1.amount { return $0.name < $1.name }
            return $0.amount > $1.amount
        }
    }
}

private extension Array where Element == TransactionRecord {
    var totalAmount: Decimal {
        reduce(Decimal(0)) { $0 + $1.amount }
    }
}
