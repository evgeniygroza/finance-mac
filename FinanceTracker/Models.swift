import Foundation

// MARK: - Models

struct Account: Identifiable, Codable {
    var id = UUID()
    var name: String
    var balance: Double
}

enum Category: String, CaseIterable, Codable, Identifiable {
    case food = "Food"
    case transport = "Transport"
    case housing = "Housing"
    case utilities = "Utilities"
    case entertainment = "Entertainment"
    case health = "Health"
    case personal = "Personal"
    case other = "Other"

    var id: String { self.rawValue }
}

struct Transaction: Identifiable, Codable {
    var id = UUID()
    var accountID: UUID
    var amount: Double
    var date: Date
    var category: Category
    var justification: String // Обоснование траты
    var isExpense: Bool
}

struct Goal: Identifiable, Codable {
    var id = UUID()
    var name: String
    var targetAmount: Double
    var savedAmount: Double

    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(savedAmount / targetAmount, 1.0)
    }
}
