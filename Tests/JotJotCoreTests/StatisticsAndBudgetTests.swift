import XCTest
@testable import JotJotCore

final class StatisticsAndBudgetTests: XCTestCase {
    private let calendar = Calendar(identifier: .gregorian)

    func testMonthlyAndYearlyStatisticsAggregateExpenses() {
        let mayFood = makeRecord(amount: 32, category: .food, date: date(2026, 5, 1), merchant: "星巴克")
        let mayTransport = makeRecord(amount: 8, category: .transport, date: date(2026, 5, 2), merchant: "地铁")
        let aprilFood = makeRecord(amount: 20, category: .food, date: date(2026, 4, 29), merchant: "午饭")
        let service = StatisticsService(calendar: calendar)

        let monthly = service.monthlySummary(for: date(2026, 5, 26), records: [mayFood, mayTransport, aprilFood])
        let yearly = service.yearlySummary(for: date(2026, 5, 26), records: [mayFood, mayTransport, aprilFood])

        XCTAssertEqual(monthly.total, Decimal(40))
        XCTAssertEqual(monthly.categorySummaries.first(where: { $0.category == .food })?.amount, Decimal(32))
        XCTAssertEqual(monthly.categorySummaries.first(where: { $0.category == .transport })?.count, 1)
        XCTAssertEqual(yearly.total, Decimal(60))
        XCTAssertEqual(yearly.monthlyTrend.first(where: { $0.month == 5 })?.amount, Decimal(40))
    }

    func testRecordsForMonthFiltersExpensesByNaturalMonthInDescendingDateOrder() {
        let mayFood = makeRecord(amount: 32, category: .food, date: date(2026, 5, 1), merchant: "星巴克")
        let mayTransport = makeRecord(amount: 8, category: .transport, date: date(2026, 5, 20), merchant: "地铁")
        let aprilFood = makeRecord(amount: 20, category: .food, date: date(2026, 4, 29), merchant: "午饭")
        let mayRefund = TransactionRecord(
            amount: 6,
            kind: .refund,
            categoryID: LedgerCategory.food.id,
            merchant: "退款",
            transactionDate: date(2026, 5, 21),
            note: nil,
            source: .manual,
            originalText: nil,
            parserConfidence: 1
        )
        let service = StatisticsService(calendar: calendar)

        let records = service.recordsForMonth(containing: date(2026, 5, 26), records: [mayFood, mayTransport, aprilFood, mayRefund])

        XCTAssertEqual(records.map(\.merchant), ["地铁", "星巴克"])
    }

    func testBudgetStatusThresholds() {
        let service = BudgetService(calendar: calendar)

        XCTAssertEqual(service.status(used: 79, limit: 100), .normal)
        XCTAssertEqual(service.status(used: 80, limit: 100), .approaching)
        XCTAssertEqual(service.status(used: 100, limit: 100), .approaching)
        XCTAssertEqual(service.status(used: 101, limit: 100), .exceeded)
    }

    func testMonthlyBudgetProgressUsesCurrentMonthAndCategory() {
        let records = [
            makeRecord(amount: 80, category: .food, date: date(2026, 5, 1), merchant: "午饭"),
            makeRecord(amount: 25, category: .transport, date: date(2026, 5, 2), merchant: "地铁"),
            makeRecord(amount: 99, category: .food, date: date(2026, 4, 1), merchant: "晚饭")
        ]
        let budgets = [
            BudgetRecord(scope: .monthlyTotal, categoryID: nil, amount: 100),
            BudgetRecord(scope: .monthlyCategory, categoryID: LedgerCategory.food.id, amount: 100)
        ]
        let service = BudgetService(calendar: calendar)

        let progress = service.progress(for: date(2026, 5, 26), budgets: budgets, records: records)

        XCTAssertEqual(progress.first(where: { $0.scope == .monthlyTotal })?.used, Decimal(105))
        XCTAssertEqual(progress.first(where: { $0.scope == .monthlyTotal })?.status, .exceeded)
        XCTAssertEqual(progress.first(where: { $0.category == .food })?.used, Decimal(80))
        XCTAssertEqual(progress.first(where: { $0.category == .food })?.status, .approaching)
    }

    func testCategoryDetailSummarizesAmountCountTrendAndTopMerchants() {
        let records = [
            makeRecord(amount: 32, category: .food, date: date(2026, 5, 1), merchant: "星巴克"),
            makeRecord(amount: 18, category: .food, date: date(2026, 5, 3), merchant: "星巴克"),
            makeRecord(amount: 28, category: .food, date: date(2026, 4, 29), merchant: "午饭"),
            makeRecord(amount: 60, category: .transport, date: date(2026, 5, 2), merchant: "地铁")
        ]
        let service = StatisticsService(calendar: calendar)

        let detail = service.categoryDetail(for: .food, date: date(2026, 5, 26), scope: .month, records: records)

        XCTAssertEqual(detail.category, .food)
        XCTAssertEqual(detail.amount, Decimal(50))
        XCTAssertEqual(detail.count, 2)
        XCTAssertEqual(detail.previousPeriodAmount, Decimal(28))
        XCTAssertEqual(detail.topMerchants.first?.name, "星巴克")
        XCTAssertEqual(detail.topMerchants.first?.amount, Decimal(50))
    }

    private func makeRecord(
        amount: Decimal,
        category: LedgerCategory,
        date: Date,
        merchant: String
    ) -> TransactionRecord {
        TransactionRecord(
            amount: amount,
            categoryID: category.id,
            merchant: merchant,
            transactionDate: date,
            note: nil,
            source: .manual,
            originalText: nil,
            parserConfidence: 1
        )
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        DateComponents(calendar: calendar, timeZone: TimeZone(secondsFromGMT: 0), year: year, month: month, day: day).date!
    }
}
