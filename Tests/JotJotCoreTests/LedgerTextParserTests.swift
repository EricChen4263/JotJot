import XCTest
@testable import JotJotCore

final class LedgerTextParserTests: XCTestCase {
    private let referenceDate = DateComponents(
        calendar: Calendar(identifier: .gregorian),
        timeZone: TimeZone(secondsFromGMT: 0),
        year: 2026,
        month: 5,
        day: 26,
        hour: 12
    ).date!

    func testParsesStarbucksTodayAsFoodExpense() {
        let parser = LedgerTextParser(now: { self.referenceDate })

        let parsed = parser.parse("星巴克 32 今天", source: .manual)

        XCTAssertEqual(parsed.amount, Decimal(32))
        XCTAssertEqual(parsed.categoryID, LedgerCategory.food.id)
        XCTAssertEqual(parsed.merchant, "星巴克")
        XCTAssertEqual(parsed.status, .complete)
        XCTAssertTrue(Calendar(identifier: .gregorian).isDate(parsed.transactionDate, inSameDayAs: referenceDate))
    }

    func testParsesYesterdayLunch() {
        let parser = LedgerTextParser(now: { self.referenceDate })

        let parsed = parser.parse("昨天午饭36", source: .manual)

        XCTAssertEqual(parsed.amount, Decimal(36))
        XCTAssertEqual(parsed.categoryID, LedgerCategory.food.id)
        XCTAssertEqual(parsed.merchant, "午饭")
        let expected = Calendar(identifier: .gregorian).date(byAdding: .day, value: -1, to: referenceDate)!
        XCTAssertTrue(Calendar(identifier: .gregorian).isDate(parsed.transactionDate, inSameDayAs: expected))
    }

    func testParsesSubwayAsTransport() {
        let parser = LedgerTextParser(now: { self.referenceDate })

        let parsed = parser.parse("地铁 8 元", source: .manual)

        XCTAssertEqual(parsed.amount, Decimal(8))
        XCTAssertEqual(parsed.categoryID, LedgerCategory.transport.id)
        XCTAssertEqual(parsed.merchant, "地铁")
    }

    func testMissingAmountNeedsAmountAndCannotCreateRecord() {
        let parser = LedgerTextParser(now: { self.referenceDate })
        let service = LedgerEntryService(store: InMemoryLedgerStore(), parser: parser)

        let parsed = parser.parse("星巴克 今天", source: .manual)

        XCTAssertEqual(parsed.status, .needsAmount)
        XCTAssertThrowsError(try service.create(from: parsed))
    }

    func testMerchantPreferenceOverridesKeywordCategory() {
        let preferences = [
            "星巴克": LedgerCategory.entertainment.id
        ]
        let parser = LedgerTextParser(now: { self.referenceDate }, merchantCategoryPreferences: preferences)

        let parsed = parser.parse("星巴克 32", source: .manual)

        XCTAssertEqual(parsed.categoryID, LedgerCategory.entertainment.id)
    }

    func testPaymentContextPrefersActualPaidAmount() {
        let parser = LedgerTextParser(now: { self.referenceDate })

        let parsed = parser.parse("美团订单 原价 48 优惠 10 实付 38 元", source: .clipboard)

        XCTAssertEqual(parsed.amount, Decimal(38))
        XCTAssertEqual(parsed.categoryID, LedgerCategory.food.id)
        XCTAssertEqual(parsed.source, .clipboard)
    }

    func testUnknownCategoryAmountRequiresConfirmationAndDoesNotDirectSave() throws {
        let parser = LedgerTextParser(now: { self.referenceDate })
        let store = InMemoryLedgerStore()
        let service = LedgerEntryService(store: store, parser: parser)

        let result = try service.createDirectly(text: "松风小铺 128 元", source: .shortcut, saveMode: .directSave)

        XCTAssertEqual(result.parsed.categoryID, LedgerCategory.other.id)
        XCTAssertEqual(result.parsed.status, .needsConfirmation)
        XCTAssertTrue(result.needsConfirmation)
        XCTAssertNil(result.record)
        XCTAssertTrue(try store.loadRecords().isEmpty)
    }
}
