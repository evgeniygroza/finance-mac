import SwiftUI

enum SidebarItem: Hashable {
    case accounts
    case expenses
    case goals
    case reports
}

struct ContentView: View {
    @State private var selectedItem: SidebarItem? = .accounts

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedItem) {
                NavigationLink(value: SidebarItem.accounts) {
                    Label("Accounts", systemImage: "creditcard")
                }
                NavigationLink(value: SidebarItem.expenses) {
                    Label("Expenses", systemImage: "list.bullet.rectangle")
                }
                NavigationLink(value: SidebarItem.goals) {
                    Label("Goals", systemImage: "target")
                }
                NavigationLink(value: SidebarItem.reports) {
                    Label("Reports", systemImage: "chart.pie")
                }
            }
            .listStyle(.sidebar)
            .navigationTitle("Finance Tracker")
        } detail: {
            switch selectedItem {
            case .accounts:
                AccountsView()
            case .expenses:
                ExpensesView()
            case .goals:
                GoalsView()
            case .reports:
                ReportsView()
            case .none:
                Text("Select an item from the sidebar")
                    .foregroundColor(.secondary)
            }
        }
    }
}
