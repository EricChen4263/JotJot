import JotJotCore
import Foundation

@MainActor
public final class LedgerAppStore: ObservableObject {
    @Published private(set) var records: [TransactionRecord] = []
    @Published private(set) var budgets: [BudgetRecord] = []
    @Published var lastMessage: String?

    private let service: LedgerEntryService
    private let store: LedgerStore

    public init(store: LedgerStore = JSONLedgerStore()) {
        self.store = store
        service = LedgerEntryService(store: store)
        reload()
    }

    func reload() {
        records = (try? service.records()) ?? []
        budgets = (try? service.budgets()) ?? []
    }

    func parse(_ text: String, source: EntrySource = .manual) -> ParsedLedgerEntry {
        service.parse(text: text, source: source)
    }

    func save(parsed: ParsedLedgerEntry) throws {
        let record = try service.create(from: parsed)
        lastMessage = "已记录：\(record.amount.jotJotCurrencyText) 元"
        reload()
    }

    func update(_ record: TransactionRecord) throws {
        try service.update(record)
        reload()
    }

    func delete(_ record: TransactionRecord) {
        try? service.delete(record)
        reload()
    }

    func saveBudget(_ budget: BudgetRecord) {
        var next = budgets
        if let index = next.firstIndex(where: { $0.id == budget.id }) {
            next[index] = budget
        } else if let index = next.firstIndex(where: { $0.scope == budget.scope && $0.categoryID == budget.categoryID }) {
            next[index] = budget
        } else {
            next.append(budget)
        }
        try? service.saveBudgets(next)
        reload()
    }

    func disableBudget(_ budget: BudgetRecord) {
        var next = budget
        next.isEnabled = false
        saveBudget(next)
    }
}
