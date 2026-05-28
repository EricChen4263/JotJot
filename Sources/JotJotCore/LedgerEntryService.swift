import Foundation

public enum SaveMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case directSave
    case openConfirmation

    public var id: String { rawValue }
}

public struct LedgerCreateResult: Equatable, Sendable {
    public var record: TransactionRecord?
    public var parsed: ParsedLedgerEntry
    public var message: String
    public var needsConfirmation: Bool

    public init(record: TransactionRecord?, parsed: ParsedLedgerEntry, message: String, needsConfirmation: Bool) {
        self.record = record
        self.parsed = parsed
        self.message = message
        self.needsConfirmation = needsConfirmation
    }
}

public final class LedgerEntryService: @unchecked Sendable {
    private let store: LedgerStore
    private let parser: LedgerTextParser
    private let now: @Sendable () -> Date

    public init(
        store: LedgerStore,
        parser: LedgerTextParser = LedgerTextParser(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.store = store
        self.parser = parser
        self.now = now
    }

    public func parse(text: String, source: EntrySource) -> ParsedLedgerEntry {
        parser.parse(text, source: source)
    }

    @discardableResult
    public func create(from parsed: ParsedLedgerEntry) throws -> TransactionRecord {
        guard let amount = parsed.amount else { throw LedgerError.missingAmount }
        var records = try store.loadRecords()
        let fingerprint = Self.fingerprint(amount: amount, date: parsed.transactionDate, merchant: parsed.merchant, originalText: parsed.originalText)
        if records.contains(where: { $0.dedupeFingerprint == fingerprint }) {
            throw LedgerError.duplicate
        }
        let createdAt = now()
        let record = TransactionRecord(
            amount: amount,
            currencyCode: parsed.currencyCode,
            kind: parsed.kind,
            categoryID: parsed.categoryID,
            merchant: parsed.merchant,
            transactionDate: parsed.transactionDate,
            note: parsed.note,
            source: parsed.source,
            originalText: parsed.originalText,
            parserConfidence: parsed.confidence,
            dedupeFingerprint: fingerprint,
            createdAt: createdAt,
            updatedAt: createdAt
        )
        records.append(record)
        try store.saveRecords(records)
        try updateMerchantPreferenceIfNeeded(merchant: parsed.merchant, categoryID: parsed.categoryID)
        return record
    }

    public func createDirectly(text: String, source: EntrySource, saveMode: SaveMode) throws -> LedgerCreateResult {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw LedgerError.emptyText }
        let parsed = parse(text: trimmed, source: source)
        guard parsed.amount != nil else {
            return LedgerCreateResult(record: nil, parsed: parsed, message: "未识别金额，请补充金额", needsConfirmation: false)
        }
        guard saveMode == .directSave,
              parsed.status == .complete,
              parsed.confidence >= 0.78,
              parsed.category != .other,
              parsed.categoryConfidence >= 0.65 else {
            return LedgerCreateResult(record: nil, parsed: parsed, message: "需要确认：\(parsed.summaryText)", needsConfirmation: true)
        }
        do {
            let record = try create(from: parsed)
            return LedgerCreateResult(record: record, parsed: parsed, message: "已记录：\(record.amount.jotJotCurrencyText) 元 · \(parsed.category.displayName) · \(record.merchant ?? "未命名")", needsConfirmation: false)
        } catch LedgerError.duplicate {
            return LedgerCreateResult(record: nil, parsed: parsed, message: "可能已记录，请确认", needsConfirmation: true)
        }
    }

    public func update(_ record: TransactionRecord) throws {
        var records = try store.loadRecords()
        guard let index = records.firstIndex(where: { $0.id == record.id }) else { return }
        var updated = record
        updated.updatedAt = now()
        records[index] = updated
        try store.saveRecords(records)
        try updateMerchantPreferenceIfNeeded(merchant: updated.merchant, categoryID: updated.categoryID)
    }

    public func delete(_ record: TransactionRecord) throws {
        var records = try store.loadRecords()
        records.removeAll { $0.id == record.id }
        try store.saveRecords(records)
    }

    public func records() throws -> [TransactionRecord] {
        try store.loadRecords().sorted { $0.transactionDate > $1.transactionDate }
    }

    public func budgets() throws -> [BudgetRecord] {
        try store.loadBudgets()
    }

    public func saveBudgets(_ budgets: [BudgetRecord]) throws {
        try store.saveBudgets(budgets)
    }

    private func updateMerchantPreferenceIfNeeded(merchant: String?, categoryID: String) throws {
        guard let merchant, !merchant.isEmpty else { return }
        var preferences = try store.loadMerchantPreferences()
        let normalized = CategoryClassifier.normalize(merchant)
        if let index = preferences.firstIndex(where: { $0.normalizedMerchant == normalized }) {
            preferences[index].categoryID = categoryID
            preferences[index].usageCount += 1
            preferences[index].lastUsedAt = now()
            preferences[index].updatedAt = now()
        } else {
            preferences.append(MerchantCategoryPreference(normalizedMerchant: normalized, categoryID: categoryID, lastUsedAt: now(), createdAt: now(), updatedAt: now()))
        }
        try store.saveMerchantPreferences(preferences)
    }

    public static func fingerprint(amount: Decimal, date: Date, merchant: String?, originalText: String) -> String {
        let day = ISO8601DateFormatter.jotJotDay.string(from: Calendar(identifier: .gregorian).startOfDay(for: date))
        let source = "\(amount.jotJotCurrencyText)|\(day)|\(merchant ?? "")|\(originalText)"
        return String(source.hashValue)
    }
}

private extension ISO8601DateFormatter {
    static let jotJotDay: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]
        return formatter
    }()
}
