import SwiftUI

struct ExpensesView: View {
    @EnvironmentObject var store: FinanceStore
    @State private var showingAddTransaction = false

    var body: some View {
        VStack(alignment: .leading) {
            List {
                ForEach(store.transactions.sorted(by: { $0.date > $1.date })) { transaction in
                    TransactionRow(transaction: transaction) {
                        store.deleteTransaction(id: transaction.id)
                    }
                }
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
            AddTransactionSheet()
                .environmentObject(store)
        }
    }
}

struct TransactionRow: View {
    var transaction: Transaction
    var onDelete: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.justification)
                    .font(.body)
                    .fontWeight(.medium)
                Text(transaction.tag.name)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.accentColor.opacity(0.1))
                    .foregroundColor(.accentColor)
                    .cornerRadius(4)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(transaction.isExpense ? "-\(transaction.amount, specifier: "%.2f")" : "+\(transaction.amount, specifier: "%.2f")")
                    .foregroundColor(transaction.isExpense ? .red : .green)
                    .fontWeight(.semibold)
                Text(transaction.date, style: .date)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
            .buttonStyle(.plain)
            .padding(.leading, 8)
        }
        .padding(.vertical, 6)
    }
}

struct AddTransactionSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var store: FinanceStore

    @State private var amount = ""
    @State private var justification = ""
    @State private var selectedTagID: UUID?
    @State private var selectedAccountID: UUID?

    @State private var newTagName = ""
    @State private var showingAddTag = false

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
                TextField("Justification", text: $justification)

                HStack {
                    Picker("Tag", selection: $selectedTagID) {
                        Text("Select Tag").tag(UUID?.none)
                        ForEach(store.tags) { tag in
                            Text(tag.name).tag(tag.id as UUID?)
                        }
                    }
                    Button(action: { showingAddTag.toggle() }) {
                        Image(systemName: "plus.circle")
                    }
                    .buttonStyle(.plain)
                    .popover(isPresented: $showingAddTag) {
                        VStack {
                            TextField("New Tag Name", text: $newTagName)
                                .textFieldStyle(.roundedBorder)
                            Button("Add") {
                                if !newTagName.isEmpty {
                                    store.addTag(name: newTagName)
                                    if let newlyAdded = store.tags.last(where: { $0.name == newTagName }) {
                                        selectedTagID = newlyAdded.id
                                    }
                                    newTagName = ""
                                    showingAddTag = false
                                }
                            }
                        }
                        .padding()
                        .frame(width: 200)
                    }
                }
            }
            .padding()

            HStack {
                Button("Cancel") { dismiss() }
                Button("Add") {
                    if let amountVal = Double(amount),
                       let accountID = selectedAccountID,
                       let tagID = selectedTagID,
                       let tag = store.tags.first(where: { $0.id == tagID }),
                       !justification.isEmpty {

                        store.addTransaction(accountID: accountID, amount: amountVal, tag: tag, justification: justification, isExpense: true)
                        dismiss()
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(selectedAccountID == nil || selectedTagID == nil || amount.isEmpty || justification.isEmpty)
            }
            .padding()
        }
        .frame(width: 380, height: 350)
        .onAppear {
            if let firstAccount = store.accounts.first {
                selectedAccountID = firstAccount.id
            }
            if let firstTag = store.tags.first {
                selectedTagID = firstTag.id
            }
        }
    }
}
