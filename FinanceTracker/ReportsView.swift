import SwiftUI

struct ReportsView: View {
    @EnvironmentObject var store: FinanceStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {

                // Summary Cards
                HStack(spacing: 20) {
                    SummaryCard(title: "Total Balance", amount: store.totalBalance, color: .primary)
                    SummaryCard(title: "Total Expenses", amount: store.totalExpenses, color: .red)
                    SummaryCard(title: "Total Saved", amount: store.totalSaved, color: .green)
                }
                .padding(.horizontal)

                Divider()

                // Expenses by Category
                Text("Expenses by Category")
                    .font(.title2)
                    .padding(.horizontal)

                let categoryExpenses = store.expensesByCategory()

                if categoryExpenses.isEmpty {
                    Text("No expenses yet.")
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                } else {
                    VStack(spacing: 15) {
                        ForEach(categoryExpenses, id: \.0) { category, amount in
                            let percentage = amount / store.totalExpenses * 100

                            HStack {
                                Text(category.rawValue)
                                    .frame(width: 100, alignment: .leading)

                                GeometryReader { geometry in
                                    Rectangle()
                                        .fill(Color.accentColor)
                                        .frame(width: geometry.size.width * CGFloat(amount / store.totalExpenses))
                                }
                                .frame(height: 20)

                                Text("\(percentage, specifier: "%.1f")%")
                                    .frame(width: 50, alignment: .trailing)

                                Text("\(amount, specifier: "%.2f")")
                                    .frame(width: 80, alignment: .trailing)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                Spacer()
            }
            .padding(.vertical)
        }
    }
}

struct SummaryCard: View {
    var title: String
    var amount: Double
    var color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text("\(amount, specifier: "%.2f")")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}
