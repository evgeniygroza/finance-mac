import SwiftUI

struct AccountsView: View {
    @EnvironmentObject var store: FinanceStore
    @State private var showingAddAccount = false
    @State private var newAccountName = ""
    @State private var newAccountBalance = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Total Balance: \(store.totalBalance, specifier: "%.2f")")
                .font(.largeTitle)
                .fontWeight(.light)
                .padding(.bottom)

            List(store.accounts) { account in
                HStack {
                    Text(account.name)
                        .font(.headline)
                    Spacer()
                    Text("\(account.balance, specifier: "%.2f")")
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
            }
            .listStyle(.inset)

            Spacer()
        }
        .padding()
        .toolbar {
            ToolbarItem {
                Button(action: { showingAddAccount = true }) {
                    Label("Add Account", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddAccount) {
            VStack {
                Text("Add New Account")
                    .font(.headline)
                    .padding()

                TextField("Account Name", text: $newAccountName)
                    .textFieldStyle(.roundedBorder)
                    .padding()

                TextField("Initial Balance", text: $newAccountBalance)
                    .textFieldStyle(.roundedBorder)
                    .padding()

                HStack {
                    Button("Cancel") {
                        showingAddAccount = false
                    }
                    Button("Add") {
                        if let balance = Double(newAccountBalance), !newAccountName.isEmpty {
                            store.addAccount(name: newAccountName, balance: balance)
                            showingAddAccount = false
                            newAccountName = ""
                            newAccountBalance = ""
                        }
                    }
                    .keyboardShortcut(.defaultAction)
                }
                .padding()
            }
            .frame(width: 300, height: 250)
        }
    }
}
