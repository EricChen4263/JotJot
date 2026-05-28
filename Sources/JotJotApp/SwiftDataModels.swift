import JotJotCore
import Foundation
import SwiftData

@available(iOS 17.0, macOS 14.0, *)
@Model
final class SwiftDataTransactionRecord {
    @Attribute(.unique) var id: UUID
    var amount: Decimal
    var currencyCode: String
    var kind: String
    var categoryID: String
    var merchant: String?
    var transactionDate: Date
    var note: String?
    var source: String
    var originalText: String?
    var parserConfidence: Double
    var dedupeFingerprint: String?
    var createdAt: Date
    var updatedAt: Date

    init(record: TransactionRecord) {
        id = record.id
        amount = record.amount
        currencyCode = record.currencyCode
        kind = record.kind.rawValue
        categoryID = record.categoryID
        merchant = record.merchant
        transactionDate = record.transactionDate
        note = record.note
        source = record.source.rawValue
        originalText = record.originalText
        parserConfidence = record.parserConfidence
        dedupeFingerprint = record.dedupeFingerprint
        createdAt = record.createdAt
        updatedAt = record.updatedAt
    }
}
