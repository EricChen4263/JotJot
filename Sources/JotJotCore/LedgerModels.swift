import Foundation

public enum TransactionKind: String, Codable, CaseIterable, Sendable {
    case expense
    case income
    case refund
}

public enum EntrySource: String, Codable, CaseIterable, Identifiable, Sendable {
    case manual
    case shortcut
    case siri
    case share
    case clipboard
    case automation

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .manual: "手动输入"
        case .shortcut: "快捷指令"
        case .siri: "Siri"
        case .share: "分享"
        case .clipboard: "剪贴板"
        case .automation: "自动化"
        }
    }
}

public enum ParseStatus: String, Codable, Sendable {
    case complete
    case needsAmount
    case needsConfirmation
    case failed
}

public enum BudgetScope: String, Codable, Sendable {
    case monthlyTotal
    case monthlyCategory
}

public enum BudgetStatus: String, Codable, Sendable {
    case unset
    case normal
    case approaching
    case exceeded

    public var displayName: String {
        switch self {
        case .unset: "未设置"
        case .normal: "正常"
        case .approaching: "接近预算"
        case .exceeded: "已超出"
        }
    }
}

public struct TransactionRecord: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var amount: Decimal
    public var currencyCode: String
    public var kind: TransactionKind
    public var categoryID: String
    public var merchant: String?
    public var transactionDate: Date
    public var note: String?
    public var source: EntrySource
    public var originalText: String?
    public var parserConfidence: Double
    public var dedupeFingerprint: String?
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        amount: Decimal,
        currencyCode: String = "CNY",
        kind: TransactionKind = .expense,
        categoryID: String,
        merchant: String?,
        transactionDate: Date,
        note: String?,
        source: EntrySource,
        originalText: String?,
        parserConfidence: Double,
        dedupeFingerprint: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.amount = amount
        self.currencyCode = currencyCode
        self.kind = kind
        self.categoryID = categoryID
        self.merchant = merchant
        self.transactionDate = transactionDate
        self.note = note
        self.source = source
        self.originalText = originalText
        self.parserConfidence = parserConfidence
        self.dedupeFingerprint = dedupeFingerprint
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public struct BudgetRecord: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var scope: BudgetScope
    public var categoryID: String?
    public var amount: Decimal
    public var currencyCode: String
    public var isEnabled: Bool
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        scope: BudgetScope,
        categoryID: String?,
        amount: Decimal,
        currencyCode: String = "CNY",
        isEnabled: Bool = true,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.scope = scope
        self.categoryID = categoryID
        self.amount = amount
        self.currencyCode = currencyCode
        self.isEnabled = isEnabled
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public struct MerchantCategoryPreference: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var normalizedMerchant: String
    public var categoryID: String
    public var usageCount: Int
    public var lastUsedAt: Date
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        normalizedMerchant: String,
        categoryID: String,
        usageCount: Int = 1,
        lastUsedAt: Date = Date(),
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.normalizedMerchant = normalizedMerchant
        self.categoryID = categoryID
        self.usageCount = usageCount
        self.lastUsedAt = lastUsedAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public struct ParsedLedgerEntry: Codable, Equatable, Sendable {
    public var amount: Decimal?
    public var currencyCode: String
    public var kind: TransactionKind
    public var categoryID: String
    public var categoryConfidence: Double
    public var merchant: String?
    public var transactionDate: Date
    public var note: String?
    public var source: EntrySource
    public var originalText: String
    public var confidence: Double
    public var status: ParseStatus
    public var candidateAmounts: [Decimal]

    public init(
        amount: Decimal?,
        currencyCode: String = "CNY",
        kind: TransactionKind = .expense,
        categoryID: String,
        categoryConfidence: Double = 0,
        merchant: String?,
        transactionDate: Date,
        note: String?,
        source: EntrySource,
        originalText: String,
        confidence: Double,
        status: ParseStatus,
        candidateAmounts: [Decimal] = []
    ) {
        self.amount = amount
        self.currencyCode = currencyCode
        self.kind = kind
        self.categoryID = categoryID
        self.categoryConfidence = categoryConfidence
        self.merchant = merchant
        self.transactionDate = transactionDate
        self.note = note
        self.source = source
        self.originalText = originalText
        self.confidence = confidence
        self.status = status
        self.candidateAmounts = candidateAmounts
    }

    public var category: LedgerCategory {
        LedgerCategory.category(for: categoryID) ?? .other
    }

    public var summaryText: String {
        guard let amount else { return "未识别金额，请补充金额" }
        let merchantText = merchant?.isEmpty == false ? merchant! : note ?? "未命名"
        return "已识别：\(amount.jotJotCurrencyText) 元 · \(category.displayName) · \(merchantText)"
    }
}

public enum LedgerError: Error, Equatable, LocalizedError {
    case missingAmount
    case emptyText
    case duplicate
    case storeUnavailable

    public var errorDescription: String? {
        switch self {
        case .missingAmount: "未识别金额，请补充金额"
        case .emptyText: "没有可记账文本"
        case .duplicate: "可能已记录，请确认"
        case .storeUnavailable: "本地存储暂不可用"
        }
    }
}

public extension Decimal {
    var jotJotCurrencyText: String {
        let number = self as NSDecimalNumber
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: number) ?? number.stringValue
    }
}
