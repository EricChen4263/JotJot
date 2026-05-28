import Foundation

public struct PendingLedgerDraft: Codable, Equatable, Sendable {
    public var text: String
    public var source: EntrySource

    public init(text: String, source: EntrySource) {
        self.text = text
        self.source = source
    }
}

public protocol PendingLedgerDraftStore: Sendable {
    func save(_ draft: PendingLedgerDraft) throws
    func load() throws -> PendingLedgerDraft?
    func clear() throws
}

public extension PendingLedgerDraftStore {
    func consume() throws -> PendingLedgerDraft? {
        let draft = try load()
        if draft != nil {
            try clear()
        }
        return draft
    }
}

public final class UserDefaultsPendingLedgerDraftStore: PendingLedgerDraftStore, @unchecked Sendable {
    public static let defaultKey = "JotJot.pendingLedgerDraft"
    public static let legacyKey = "AutoLedger.pendingLedgerDraft"

    private let userDefaults: UserDefaults
    private let key: String
    private let legacyKey: String?
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(
        userDefaults: UserDefaults = .standard,
        key: String = UserDefaultsPendingLedgerDraftStore.defaultKey,
        legacyKey: String? = UserDefaultsPendingLedgerDraftStore.legacyKey
    ) {
        self.userDefaults = userDefaults
        self.key = key
        self.legacyKey = legacyKey == key ? nil : legacyKey
    }

    public func save(_ draft: PendingLedgerDraft) throws {
        let data = try encoder.encode(draft)
        userDefaults.set(data, forKey: key)
    }

    public func load() throws -> PendingLedgerDraft? {
        if let data = userDefaults.data(forKey: key) {
            return try decoder.decode(PendingLedgerDraft.self, from: data)
        }
        guard let legacyKey, let data = userDefaults.data(forKey: legacyKey) else { return nil }
        let draft = try decoder.decode(PendingLedgerDraft.self, from: data)
        try save(draft)
        userDefaults.removeObject(forKey: legacyKey)
        return draft
    }

    public func clear() throws {
        userDefaults.removeObject(forKey: key)
        if let legacyKey {
            userDefaults.removeObject(forKey: legacyKey)
        }
    }
}
