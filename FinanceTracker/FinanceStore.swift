import Foundation
import Combine

class FinanceStore: ObservableObject {
    @Published var accounts: [Account] = []
    @Published var transactions: [Transaction] = []
    @Published var goals: [Goal] = []

    // MARK: - Accounts
    func addAccount(name: String, balance: Double) {
        let newAccount = Account(name: name, balance: balance)
        accounts.append(newAccount)
    }

    // MARK: - Transactions
    func addTransaction(accountID: UUID, amount: Double, category: Category, justification: String, isExpense: Bool = true) {
        let transaction = Transaction(accountID: accountID, amount: amount, date: Date(), category: category, justification: justification, isExpense: isExpense)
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

    // MARK: - Goals
    func addGoal(name: String, targetAmount: Double) {
        let goal = Goal(name: name, targetAmount: targetAmount, savedAmount: 0)
        goals.append(goal)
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

    func expensesByCategory() -> [(Category, Double)] {
        var dict: [Category: Double] = [:]
        for transaction in transactions where transaction.isExpense {
            dict[transaction.category, default: 0] += transaction.amount
        }
        return dict.sorted { $0.value > $1.value }
    }

    // Mock data for initial view
    func loadMockData() {
        if accounts.isEmpty {
            let cash = Account(name: "Cash", balance: 50000)
            let card = Account(name: "Main Card", balance: 150000)
            accounts = [cash, card]

            addTransaction(accountID: card.id, amount: 2500, category: .food, justification: "Groceries")
            addTransaction(accountID: card.id, amount: 500, category: .transport, justification: "Taxi")
            addTransaction(accountID: cash.id, amount: 1500, category: .entertainment, justification: "Movies")

            addGoal(name: "New MacBook", targetAmount: 200000)
            contributeToGoal(goalID: goals[0].id, amount: 50000)
        }
    }
}
