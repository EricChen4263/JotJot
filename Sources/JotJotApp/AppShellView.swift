import SwiftUI

public struct AppShellView: View {
    @State private var selectedTab: Tab = .home

    enum Tab: String, CaseIterable {
        case home = "记账"
        case stats = "统计"
        case transactions = "流水"
        case budget = "预算"

        var systemImage: String {
            switch self {
            case .home: "square.and.pencil.circle"
            case .stats: "chart.bar"
            case .transactions: "list.bullet.rectangle"
            case .budget: "creditcard"
            }
        }

        var filledSystemImage: String {
            switch self {
            // square.and.pencil 无 fill 变体，改用 square.and.pencil.circle / .circle.fill 对
            case .home: "square.and.pencil.circle.fill"
            case .stats: "chart.bar.fill"
            case .transactions: "list.bullet.rectangle.fill"
            case .budget: "creditcard.fill"
            }
        }
    }

    public var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            #if os(iOS)
            .toolbar(.hidden, for: .tabBar)
            #endif
            .tag(Tab.home)

            NavigationStack {
                StatisticsView()
            }
            #if os(iOS)
            .toolbar(.hidden, for: .tabBar)
            #endif
            .tag(Tab.stats)

            NavigationStack {
                TransactionListView()
            }
            #if os(iOS)
            .toolbar(.hidden, for: .tabBar)
            #endif
            .tag(Tab.transactions)

            NavigationStack {
                BudgetView()
            }
            #if os(iOS)
            .toolbar(.hidden, for: .tabBar)
            #endif
            .tag(Tab.budget)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            customTabBar
        }
    }

    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    HStack(spacing: AppTheme.Spacing.xxs) {
                        Image(systemName: selectedTab == tab
                            ? tab.filledSystemImage
                            : tab.systemImage)
                            .font(.subheadline)
                        Text(tab.rawValue)
                            .font(.caption.weight(selectedTab == tab ? .semibold : .regular))
                    }
                    .padding(.horizontal, AppTheme.Spacing.sm)
                    .padding(.vertical, AppTheme.Spacing.xs)
                    .background(
                        Group {
                            if selectedTab == tab {
                                AppTheme.Colors.primaryContainer
                            } else {
                                Color.clear
                            }
                        }
                    )
                    .foregroundStyle(
                        selectedTab == tab
                            ? AppTheme.Colors.primary
                            : AppTheme.Colors.textSecondary
                    )
                    .cornerRadius(AppTheme.CornerRadius.pill)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .accessibilityLabel("\(tab.rawValue)标签\(selectedTab == tab ? "，已选中" : "")")
            }
        }
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.top, AppTheme.Spacing.xs)
        .background {
            Rectangle()
                .fill(.regularMaterial)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}
