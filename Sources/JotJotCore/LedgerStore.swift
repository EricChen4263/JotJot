import Foundation

public protocol LedgerStore: AnyObject, Sendable {
    func loadRecords() throws -> [TransactionRecord]
    func saveRecords(_ records: [TransactionRecord]) throws
    func loadBudgets() throws -> [BudgetRecord]
    func saveBudgets(_ budgets: [BudgetRecord]) throws
    func loadMerchantPreferences() throws -> [MerchantCategoryPreference]
    func saveMerchantPreferences(_ preferences: [MerchantCategoryPreference]) throws
}

public final class InMemoryLedgerStore: LedgerStore, @unchecked Sendable {
    private var records: [TransactionRecord]
    private var budgets: [BudgetRecord]
    private var preferences: [MerchantCategoryPreference]
    private let lock = NSLock()

    public init(
        records: [TransactionRecord] = [],
        budgets: [BudgetRecord] = [],
        preferences: [MerchantCategoryPreference] = []
    ) {
        self.records = records
        self.budgets = budgets
        self.preferences = preferences
    }

    public func loadRecords() throws -> [TransactionRecord] {
        lock.withLock { records }
    }

    public func saveRecords(_ records: [TransactionRecord]) throws {
        lock.withLock { self.records = records }
    }

    public func loadBudgets() throws -> [BudgetRecord] {
        lock.withLock { budgets }
    }

    public func saveBudgets(_ budgets: [BudgetRecord]) throws {
        lock.withLock { self.budgets = budgets }
    }

    public func loadMerchantPreferences() throws -> [MerchantCategoryPreference] {
        lock.withLock { preferences }
    }

    public func saveMerchantPreferences(_ preferences: [MerchantCategoryPreference]) throws {
        lock.withLock { self.preferences = preferences }
    }
}

public final class JSONLedgerStore: LedgerStore, @unchecked Sendable {
    private struct Snapshot: Codable {
        var records: [TransactionRecord] = []
        var budgets: [BudgetRecord] = []
        var preferences: [MerchantCategoryPreference] = []
    }

    private let fileURL: URL
    private let lock = NSLock()
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(fileURL: URL = JSONLedgerStore.defaultFileURL()) {
        self.fileURL = fileURL
        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }

    public static func defaultFileURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("JotJot", isDirectory: true).appendingPathComponent("ledger.json")
    }

    public func loadRecords() throws -> [TransactionRecord] {
        try lock.withLock { try loadSnapshot().records }
    }

    public func saveRecords(_ records: [TransactionRecord]) throws {
        try lock.withLock {
            var snapshot = try loadSnapshot()
            snapshot.records = records
            try saveSnapshot(snapshot)
        }
    }

    public func loadBudgets() throws -> [BudgetRecord] {
        try lock.withLock { try loadSnapshot().budgets }
    }

    public func saveBudgets(_ budgets: [BudgetRecord]) throws {
        try lock.withLock {
            var snapshot = try loadSnapshot()
            snapshot.budgets = budgets
            try saveSnapshot(snapshot)
        }
    }

    public func loadMerchantPreferences() throws -> [MerchantCategoryPreference] {
        try lock.withLock { try loadSnapshot().preferences }
    }

    public func saveMerchantPreferences(_ preferences: [MerchantCategoryPreference]) throws {
        try lock.withLock {
            var snapshot = try loadSnapshot()
            snapshot.preferences = preferences
            try saveSnapshot(snapshot)
        }
    }

    private func loadSnapshot() throws -> Snapshot {
        if !FileManager.default.fileExists(atPath: fileURL.path),
           let legacyFileURL,
           FileManager.default.fileExists(atPath: legacyFileURL.path) {
            try migrateLegacySnapshot(from: legacyFileURL)
        }
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return Snapshot() }
        let data = try Data(contentsOf: fileURL)
        return try decoder.decode(Snapshot.self, from: data)
    }

    private func saveSnapshot(_ snapshot: Snapshot) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try encoder.encode(snapshot)
        try data.write(to: fileURL, options: [.atomic])
    }

    private var legacyFileURL: URL? {
        let directoryURL = fileURL.deletingLastPathComponent()
        guard directoryURL.lastPathComponent == "JotJot" else { return nil }
        return directoryURL
            .deletingLastPathComponent()
            .appendingPathComponent("AutoLedger", isDirectory: true)
            .appendingPathComponent(fileURL.lastPathComponent)
    }

    private func migrateLegacySnapshot(from legacyFileURL: URL) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: legacyFileURL, to: fileURL)
    }
}

private extension NSLock {
    func withLock<T>(_ body: () throws -> T) rethrows -> T {
        lock()
        defer { unlock() }
        return try body()
    }
}
