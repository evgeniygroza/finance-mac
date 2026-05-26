import SwiftUI

struct ExpensesView: View {
    @EnvironmentObject var store: FinanceStore
    @State private var showingAddTransaction = false

    var body: some View {
        VStack(alignment: .leading) {
            List(store.transactions.filter { $0.isExpense }.sorted(by: { $0.date > $1.date })) { transaction in
                HStack {
                    VStack(alignment: .leading) {
                        Text(transaction.justification)
                            .font(.headline)
                        Text(transaction.category.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("-\(transaction.amount, specifier: "%.2f")")
                            .foregroundColor(.red)
                            .fontWeight(.medium)
                        Text(transaction.date, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
            .listStyle(.inset)
        }
        .toolbar {
            ToolbarItem {
                Button(action: { showingAddTransaction = true }) {
                    Label("Add Expense", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddTransaction) {
            AddTransactionSheet(isPresented: $showingAddTransaction)
                .environmentObject(store)
        }
    }
}

struct AddTransactionSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var store: FinanceStore

    @State private var amount = ""
    @State private var justification = ""
    @State private var selectedCategory: Category = .other
    @State private var selectedAccountID: UUID?

    var body: some View {
        VStack {
            Text("Add Expense")
                .font(.headline)
                .padding()

            Form {
                if !store.accounts.isEmpty {
                    Picker("Account", selection: $selectedAccountID) {
                        Text("Select Account").tag(UUID?.none)
                        ForEach(store.accounts) { account in
                            Text(account.name).tag(account.id as UUID?)
                        }
                    }
                }

                TextField("Amount", text: $amount)
                TextField("Justification (Description)", text: $justification)

                Picker("Category", selection: $selectedCategory) {
                    ForEach(Category.allCases) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
            }
            .padding()

            HStack {
                Button("Cancel") { isPresented = false }
                Button("Add") {
                    if let amountVal = Double(amount), let accountID = selectedAccountID, !justification.isEmpty {
                        store.addTransaction(accountID: accountID, amount: amountVal, category: selectedCategory, justification: justification, isExpense: true)
                        isPresented = false
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(selectedAccountID == nil || amount.isEmpty || justification.isEmpty)
            }
            .padding()
        }
        .frame(width: 350, height: 350)
        .onAppear {
            if let firstAccount = store.accounts.first {
                selectedAccountID = firstAccount.id
            }
        }
    }
}
