import AppIntents
import JotJotCore
import Combine
import Foundation

@available(iOS 17.0, macOS 14.0, *)
public enum EntrySourceParameter: String, AppEnum {
    case shortcut
    case siri
    case share
    case clipboard
    case automation

    public static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "来源")
    public static var caseDisplayRepresentations: [EntrySourceParameter: DisplayRepresentation] {
        [
            .shortcut: "快捷指令",
            .siri: "Siri",
            .share: "分享",
            .clipboard: "剪贴板",
            .automation: "自动化"
        ]
    }

    var source: EntrySource {
        switch self {
        case .shortcut: .shortcut
        case .siri: .siri
        case .share: .share
        case .clipboard: .clipboard
        case .automation: .automation
        }
    }
}

@available(iOS 17.0, macOS 14.0, *)
public enum SaveModeParameter: String, AppEnum {
    case directSave
    case openConfirmation

    public static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "保存方式")
    public static var caseDisplayRepresentations: [SaveModeParameter: DisplayRepresentation] {
        [
            .directSave: "高置信度直接保存",
            .openConfirmation: "打开确认"
        ]
    }

    var saveMode: SaveMode {
        switch self {
        case .directSave: .directSave
        case .openConfirmation: .openConfirmation
        }
    }
}

@available(iOS 17.0, macOS 14.0, *)
public struct CreateLedgerEntryIntent: AppIntent {
    public static let title: LocalizedStringResource = "记一笔消费"
    public static let description = IntentDescription("接收消费文本，解析并记录到 JotJot。外部文本均由用户通过快捷指令、Siri、分享或剪贴板主动提交。")
    public static let openAppWhenRun = true

    @Parameter(title: "消费文本", inputConnectionBehavior: .connectToPreviousIntentResult)
    public var text: String

    @Parameter(title: "来源")
    public var sourceHint: EntrySourceParameter

    @Parameter(title: "保存方式")
    public var saveMode: SaveModeParameter

    public init() {
        text = ""
        sourceHint = .shortcut
        saveMode = .openConfirmation
    }

    public func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        let service = LedgerEntryService(store: JSONLedgerStore())
        do {
            let result = try service.createDirectly(text: text, source: sourceHint.source, saveMode: saveMode.saveMode)
            let message: String
            if result.needsConfirmation {
                await AppIntentHandoffCenter.shared.setPendingText(text, source: sourceHint.source)
                message = "需要确认：\(result.parsed.summaryText)"
            } else {
                message = result.message
            }
            return .result(value: message, dialog: "\(message)")
        } catch let error as LedgerError {
            let message = error.localizedDescription
            return .result(value: message, dialog: "\(message)")
        } catch {
            let message = "暂时无法记账，请稍后重试"
            return .result(value: message, dialog: "\(message)")
        }
    }
}

@available(iOS 17.0, macOS 14.0, *)
public struct ParseLedgerTextIntent: AppIntent {
    public static let title: LocalizedStringResource = "解析消费文本"
    public static let description = IntentDescription("只解析消费文本并返回摘要，不创建流水。")
    public static let openAppWhenRun = false

    @Parameter(title: "消费文本", inputConnectionBehavior: .connectToPreviousIntentResult)
    public var text: String

    @Parameter(title: "来源")
    public var sourceHint: EntrySourceParameter

    public init() {
        text = ""
        sourceHint = .shortcut
    }

    public func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        let parsed = LedgerTextParser().parse(text, source: sourceHint.source)
        let message = parsed.summaryText
        return .result(value: message, dialog: "\(message)")
    }
}

@available(iOS 17.0, macOS 14.0, *)
@MainActor
public final class AppIntentHandoffCenter: ObservableObject {
    public static let shared = AppIntentHandoffCenter()
    public static let pendingTextDidChangeNotification = Notification.Name("JotJotPendingIntentTextDidChange")

    @Published public private(set) var pendingRevision = UUID()
    public var pendingText: String?
    public var pendingSource: EntrySource = .shortcut

    private let draftStore: PendingLedgerDraftStore

    private init(draftStore: PendingLedgerDraftStore = UserDefaultsPendingLedgerDraftStore()) {
        self.draftStore = draftStore
    }

    public func setPendingText(_ text: String, source: EntrySource) {
        pendingText = text
        pendingSource = source
        try? draftStore.save(PendingLedgerDraft(text: text, source: source))
        pendingRevision = UUID()
        NotificationCenter.default.post(name: Self.pendingTextDidChangeNotification, object: nil)
    }

    public func consumePendingText() -> (text: String, source: EntrySource)? {
        let value: (text: String, source: EntrySource)?
        if let pendingText {
            value = (pendingText, pendingSource)
            try? draftStore.clear()
        } else if let draft = try? draftStore.consume() {
            value = (draft.text, draft.source)
        } else {
            value = nil
        }
        self.pendingText = nil
        pendingSource = .shortcut
        return value
    }
}

@available(iOS 17.0, macOS 14.0, *)
public struct JotJotShortcutsProvider: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CreateLedgerEntryIntent(),
            phrases: [
                "用 \(.applicationName) 记账",
                "在 \(.applicationName) 记录消费",
                "用 \(.applicationName) 记一笔消费",
                "用 \(.applicationName) 记一笔午饭"
            ],
            shortTitle: "记一笔消费",
            systemImageName: "plus.circle"
        )

        AppShortcut(
            intent: ParseLedgerTextIntent(),
            phrases: [
                "用 \(.applicationName) 解析消费",
                "用 \(.applicationName) 解析消费文本"
            ],
            shortTitle: "解析消费文本",
            systemImageName: "text.magnifyingglass"
        )
    }
}
