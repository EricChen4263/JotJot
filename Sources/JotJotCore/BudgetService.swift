import Foundation

public struct BudgetProgress: Identifiable, Equatable, Sendable {
    public var id: String
    public var scope: BudgetScope
    public var category: LedgerCategory?
    public var limit: Decimal
    public var used: Decimal
    public var remaining: Decimal
    public var ratio: Decimal
    public var status: BudgetStatus

    public var title: String {
        switch scope {
        case .monthlyTotal: "本月总预算"
        case .monthlyCategory: "\(category?.displayName ?? "分类")预算"
        }
    }
}

public struct BudgetService: Sendable {
    private let calendar: Calendar

    public init(calendar: Calendar = Calendar(identifier: .gregorian)) {
        self.calendar = calendar
    }

    public func status(used: Decimal, limit: Decimal) -> BudgetStatus {
        guard limit > 0 else { return .unset }
        let ratio = used / limit
        if ratio > 1 { return .exceeded }
        if ratio >= Decimal(string: "0.8")! { return .approaching }
        return .normal
    }

    public func progress(for date: Date, budgets: [BudgetRecord], records: [TransactionRecord]) -> [BudgetProgress] {
        guard let month = calendar.dateInterval(of: .month, for: date) else { return [] }
        let monthlyRecords = records.filter { record in
            record.kind == .expense && month.contains(record.transactionDate)
        }
        return budgets.filter(\.isEnabled).compactMap { budget in
            let category = budget.categoryID.flatMap(LedgerCategory.category(for:))
            let used: Decimal
            switch budget.scope {
            case .monthlyTotal:
                used = monthlyRecords.reduce(0) { $0 + $1.amount }
            case .monthlyCategory:
                guard let categoryID = budget.categoryID else { return nil }
                used = monthlyRecords.filter { $0.categoryID == categoryID }.reduce(0) { $0 + $1.amount }
            }
            let ratio = budget.amount > 0 ? used / budget.amount : 0
            let remaining = budget.amount - used
            let status = status(used: used, limit: budget.amount)
            return BudgetProgress(
                id: budget.id.uuidString,
                scope: budget.scope,
                category: category,
                limit: budget.amount,
                used: used,
                remaining: remaining,
                ratio: ratio,
                status: status
            )
        }
        .sorted { lhs, rhs in
            if lhs.scope != rhs.scope { return lhs.scope == .monthlyTotal }
            return (lhs.category?.displayName ?? "") < (rhs.category?.displayName ?? "")
        }
    }
}
