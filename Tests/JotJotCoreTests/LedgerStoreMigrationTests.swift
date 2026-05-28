import XCTest
@testable import JotJotCore

final class LedgerStoreMigrationTests: XCTestCase {
    func testDefaultLedgerPathUsesJotJotDirectory() {
        let url = JSONLedgerStore.defaultFileURL()

        XCTAssertEqual(url.lastPathComponent, "ledger.json")
        XCTAssertEqual(url.deletingLastPathComponent().lastPathComponent, "JotJot")
    }

    func testJSONLedgerStoreMigratesLegacyAutoLedgerFileWhenNewFileIsMissing() throws {
        let rootURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("JotJotLedgerStoreMigrationTests-\(UUID().uuidString)", isDirectory: true)
        defer {
            try? FileManager.default.removeItem(at: rootURL)
        }
        let legacyURL = rootURL
            .appendingPathComponent("AutoLedger", isDirectory: true)
            .appendingPathComponent("ledger.json")
        let newURL = rootURL
            .appendingPathComponent("JotJot", isDirectory: true)
            .appendingPathComponent("ledger.json")
        let record = TransactionRecord(
            amount: 32,
            categoryID: LedgerCategory.food.id,
            merchant: "星巴克",
            transactionDate: Date(timeIntervalSince1970: 1_779_750_000),
            note: nil,
            source: .manual,
            originalText: "星巴克 32 今天",
            parserConfidence: 1
        )
        try JSONLedgerStore(fileURL: legacyURL).saveRecords([record])

        let store = JSONLedgerStore(fileURL: newURL)

        let records = try store.loadRecords()
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records.first?.amount, record.amount)
        XCTAssertEqual(records.first?.merchant, record.merchant)
        XCTAssertEqual(records.first?.originalText, record.originalText)
        XCTAssertTrue(FileManager.default.fileExists(atPath: newURL.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: legacyURL.path))
    }

    func testJSONLedgerStoreUsesNewJotJotFileWhenBothNewAndLegacyFilesExist() throws {
        let rootURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("JotJotLedgerStoreMigrationTests-\(UUID().uuidString)", isDirectory: true)
        defer {
            try? FileManager.default.removeItem(at: rootURL)
        }
        let legacyURL = rootURL
            .appendingPathComponent("AutoLedger", isDirectory: true)
            .appendingPathComponent("ledger.json")
        let newURL = rootURL
            .appendingPathComponent("JotJot", isDirectory: true)
            .appendingPathComponent("ledger.json")
        let legacyRecord = TransactionRecord(
            amount: 8,
            categoryID: LedgerCategory.transport.id,
            merchant: "地铁",
            transactionDate: Date(timeIntervalSince1970: 1_779_750_000),
            note: nil,
            source: .clipboard,
            originalText: "地铁 8 元",
            parserConfidence: 1
        )
        let newRecord = TransactionRecord(
            amount: 36,
            categoryID: LedgerCategory.food.id,
            merchant: "午饭",
            transactionDate: Date(timeIntervalSince1970: 1_779_836_400),
            note: nil,
            source: .manual,
            originalText: "昨天午饭36",
            parserConfidence: 1
        )
        try JSONLedgerStore(fileURL: legacyURL).saveRecords([legacyRecord])
        try JSONLedgerStore(fileURL: newURL).saveRecords([newRecord])

        let store = JSONLedgerStore(fileURL: newURL)

        let records = try store.loadRecords()
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records.first?.amount, newRecord.amount)
        XCTAssertEqual(records.first?.merchant, newRecord.merchant)
        XCTAssertEqual(records.first?.originalText, newRecord.originalText)
    }
}
