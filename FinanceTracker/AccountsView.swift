import SwiftUI

struct AccountsView: View {
    @EnvironmentObject var store: FinanceStore
    @State private var showingAddAccount = false
    @State private var accountToEdit: Account?

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Total Balance")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text("\(store.totalBalance, specifier: "%.2f")")
                .font(.system(size: 40, weight: .light, design: .rounded))
                .padding(.bottom, 10)

            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 250))], spacing: 16) {
                    ForEach(store.accounts) { account in
                        AccountCardView(account: account, onEdit: {
                            accountToEdit = account
                        }, onDelete: {
                            store.deleteAccount(id: account.id)
                        })
                    }
                }
                .padding(.horizontal, 2)
            }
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
            AccountFormSheet(isPresented: $showingAddAccount)
                .environmentObject(store)
        }
        .sheet(item: $accountToEdit) { account in
            AccountFormSheet(isPresented: .constant(true), editingAccount: account) {
                accountToEdit = nil
            }
            .environmentObject(store)
        }
    }
}

struct AccountCardView: View {
    var account: Account
    var onEdit: () -> Void
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(account.name)
                    .font(.headline)
                Spacer()
                Menu {
                    Button("Edit", action: onEdit)
                    Button("Delete", role: .destructive, action: onDelete)
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.secondary)
                }
                .menuStyle(.borderlessButton)
                .frame(width: 20)
            }

            Text("\(account.balance, specifier: "%.2f")")
                .font(.title2)
                .fontWeight(.medium)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct AccountFormSheet: View {
    @Binding var isPresented: Bool
    var editingAccount: Account?
    var onDismiss: (() -> Void)? = nil

    @EnvironmentObject var store: FinanceStore
    @Environment(\.dismiss) var dismiss

    @State private var name: String = ""
    @State private var balance: String = ""

    var body: some View {
        VStack {
            Text(editingAccount == nil ? "Add Account" : "Edit Account")
                .font(.headline)
                .padding()

            Form {
                TextField("Account Name", text: $name)
                TextField("Balance", text: $balance)
            }
            .padding()

            HStack {
                Button("Cancel") {
                    close()
                }
                Button(editingAccount == nil ? "Add" : "Save") {
                    if let balanceVal = Double(balance), !name.isEmpty {
                        if let account = editingAccount {
                            store.updateAccount(id: account.id, newName: name, newBalance: balanceVal)
                        } else {
                            store.addAccount(name: name, balance: balanceVal)
                        }
                        close()
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty || balance.isEmpty)
            }
            .padding()
        }
        .frame(width: 300, height: 200)
        .onAppear {
            if let account = editingAccount {
                name = account.name
                balance = String(account.balance)
            }
        }
    }

    private func close() {
        if let onDismiss = onDismiss {
            onDismiss()
        } else {
            isPresented = false
        }
        dismiss()
    }
}
