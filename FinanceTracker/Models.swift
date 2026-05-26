import Foundation
import SwiftUI

// MARK: - Models

struct Account: Identifiable, Codable {
    var id = UUID()
    var name: String
    var balance: Double
}

struct ExpenseTag: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String

    static let defaultTags: [ExpenseTag] = [
        ExpenseTag(name: "Food"),
        ExpenseTag(name: "Transport"),
        ExpenseTag(name: "Housing"),
        ExpenseTag(name: "Utilities"),
        ExpenseTag(name: "Entertainment"),
        ExpenseTag(name: "Health"),
        ExpenseTag(name: "Personal"),
        ExpenseTag(name: "Other")
    ]
}

struct Transaction: Identifiable, Codable {
    var id = UUID()
    var accountID: UUID
    var amount: Double
    var date: Date
    var tag: ExpenseTag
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
