import JotJotCore
import JotJotIntents
import SwiftUI

@main public struct JotJotApp: App {
    @StateObject private var store = LedgerAppStore()

    public init() {}

    public var body: some Scene {
        WindowGroup {
            AppShellView()
                .environmentObject(store)
        }
    }
}
