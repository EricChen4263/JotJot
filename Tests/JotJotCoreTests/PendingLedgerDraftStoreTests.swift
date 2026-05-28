import XCTest
@testable import JotJotCore

final class PendingLedgerDraftStoreTests: XCTestCase {
    func testUserDefaultsStorePersistsPendingDraftAcrossInstancesAndClearsOnConsume() throws {
        let suiteName = "JotJotPendingDraftStoreTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer {
            defaults.removePersistentDomain(forName: suiteName)
        }
        let firstStore = UserDefaultsPendingLedgerDraftStore(userDefaults: defaults)
        let expected = PendingLedgerDraft(text: "星巴克 32 今天", source: .share)

        try firstStore.save(expected)
        let secondStore = UserDefaultsPendingLedgerDraftStore(userDefaults: defaults)

        XCTAssertEqual(try secondStore.load(), expected)
        XCTAssertEqual(try secondStore.consume(), expected)
        XCTAssertNil(try secondStore.load())
        XCTAssertNil(try secondStore.consume())
    }

    func testUserDefaultsStoreMigratesLegacyPendingDraftKeyAndClearsItOnConsume() throws {
        let suiteName = "JotJotPendingDraftStoreTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer {
            defaults.removePersistentDomain(forName: suiteName)
        }
        let legacyStore = UserDefaultsPendingLedgerDraftStore(
            userDefaults: defaults,
            key: "AutoLedger.pendingLedgerDraft"
        )
        let expected = PendingLedgerDraft(text: "昨天 地铁 8 元", source: .clipboard)
        try legacyStore.save(expected)

        let store = UserDefaultsPendingLedgerDraftStore(userDefaults: defaults)

        XCTAssertEqual(try store.load(), expected)
        XCTAssertNil(defaults.data(forKey: "AutoLedger.pendingLedgerDraft"))
        XCTAssertNotNil(defaults.data(forKey: "JotJot.pendingLedgerDraft"))
        XCTAssertEqual(try store.consume(), expected)
        XCTAssertNil(defaults.data(forKey: "AutoLedger.pendingLedgerDraft"))
        XCTAssertNil(defaults.data(forKey: "JotJot.pendingLedgerDraft"))
    }
}
