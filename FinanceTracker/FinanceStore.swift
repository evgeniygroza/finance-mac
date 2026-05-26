import Foundation
import Combine

class FinanceStore: ObservableObject {
    @Published var accounts: [Account] = []
    @Published var transactions: [Transaction] = []
    @Published var goals: [Goal] = []
    @Published var tags: [ExpenseTag] = ExpenseTag.defaultTags

    // MARK: - Accounts
    func addAccount(name: String, balance: Double) {
        let newAccount = Account(name: name, balance: balance)
        accounts.append(newAccount)
    }

    func updateAccount(id: UUID, newName: String, newBalance: Double) {
        if let index = accounts.firstIndex(where: { $0.id == id }) {
            accounts[index].name = newName
            accounts[index].balance = newBalance
        }
    }

    func deleteAccount(id: UUID) {
        accounts.removeAll { $0.id == id }
        // Optionally, remove or handle transactions linked to this account
    }

    // MARK: - Tags
    func addTag(name: String) {
        guard !tags.contains(where: { $0.name.lowercased() == name.lowercased() }) else { return }
        tags.append(ExpenseTag(name: name))
    }

    // MARK: - Transactions
    func addTransaction(accountID: UUID, amount: Double, tag: ExpenseTag, justification: String, isExpense: Bool = true) {
        let transaction = Transaction(accountID: accountID, amount: amount, date: Date(), tag: tag, justification: justification, isExpense: isExpense)
        transactions.append(transaction)

        // Update account balance
        if let index = accounts.firstIndex(where: { $0.id == accountID }) {
            if isExpense {
                accounts[index].balance -= amount
            } else {
                accounts[index].balance += amount
            }
        }
    }

    func deleteTransaction(id: UUID) {
        if let transaction = transactions.first(where: { $0.id == id }) {
            // Revert account balance
            if let index = accounts.firstIndex(where: { $0.id == transaction.accountID }) {
                if transaction.isExpense {
                    accounts[index].balance += transaction.amount
                } else {
                    accounts[index].balance -= transaction.amount
                }
            }
            transactions.removeAll { $0.id == id }
        }
    }

    // MARK: - Goals
    func addGoal(name: String, targetAmount: Double) {
        let goal = Goal(name: name, targetAmount: targetAmount, savedAmount: 0)
        goals.append(goal)
    }

    func updateGoal(id: UUID, newName: String, newTarget: Double) {
        if let index = goals.firstIndex(where: { $0.id == id }) {
            goals[index].name = newName
            goals[index].targetAmount = newTarget
        }
    }

    func deleteGoal(id: UUID) {
        goals.removeAll { $0.id == id }
    }

    func contributeToGoal(goalID: UUID, amount: Double) {
        if let index = goals.firstIndex(where: { $0.id == goalID }) {
            goals[index].savedAmount += amount
        }
    }

    // MARK: - Reports

    var totalBalance: Double {
        accounts.reduce(0) { $0 + $1.balance }
    }

    var totalExpenses: Double {
        transactions.filter { $0.isExpense }.reduce(0) { $0 + $1.amount }
    }

    var totalSaved: Double {
        goals.reduce(0) { $0 + $1.savedAmount }
    }

    func expensesByTag() -> [(ExpenseTag, Double)] {
        var dict: [ExpenseTag: Double] = [:]
        for transaction in transactions where transaction.isExpense {
            dict[transaction.tag, default: 0] += transaction.amount
        }
        return dict.sorted { $0.value > $1.value }
    }

    // Mock data for initial view
    func loadMockData() {
        if accounts.isEmpty {
            let cash = Account(name: "Cash", balance: 50000)
            let card = Account(name: "Main Card", balance: 150000)
            accounts = [cash, card]

            if tags.count >= 5 {
                addTransaction(accountID: card.id, amount: 2500, tag: tags[0], justification: "Groceries")
                addTransaction(accountID: card.id, amount: 500, tag: tags[1], justification: "Taxi")
                addTransaction(accountID: cash.id, amount: 1500, tag: tags[4], justification: "Movies")
            }

            addGoal(name: "New MacBook", targetAmount: 200000)
            contributeToGoal(goalID: goals[0].id, amount: 50000)
        }
    }
}
