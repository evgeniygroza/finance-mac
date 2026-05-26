import SwiftUI

struct ReportsView: View {
    @EnvironmentObject var store: FinanceStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {

                // Summary Cards
                HStack(spacing: 20) {
                    SummaryCard(title: "Total Balance", amount: store.totalBalance, color: .primary, icon: "building.columns")
                    SummaryCard(title: "Total Expenses", amount: store.totalExpenses, color: .red, icon: "arrow.down.right.circle")
                    SummaryCard(title: "Total Saved", amount: store.totalSaved, color: .green, icon: "leaf")
                }
                .padding(.horizontal)

                Divider()
                    .padding(.horizontal)

                // Expenses by Category
                Text("Expenses Overview")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .padding(.horizontal)

                let categoryExpenses = store.expensesByTag()

                if categoryExpenses.isEmpty {
                    Text("No expenses logged yet.")
                        .foregroundColor(.secondary)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .center)
                } else {
                    VStack(spacing: 16) {
                        ForEach(categoryExpenses, id: \.0) { tag, amount in
                            let percentage = amount / store.totalExpenses * 100

                            HStack {
                                Text(tag.name)
                                    .font(.system(.body, design: .rounded))
                                    .frame(width: 120, alignment: .leading)

                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        Rectangle()
                                            .fill(Color.secondary.opacity(0.1))
                                            .cornerRadius(4)

                                        Rectangle()
                                            .fill(Color.accentColor.opacity(0.8))
                                            .frame(width: geometry.size.width * CGFloat(amount / store.totalExpenses))
                                            .cornerRadius(4)
                                    }
                                }
                                .frame(height: 12)

                                Text("\(percentage, specifier: "%.1f")%")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .frame(width: 50, alignment: .trailing)

                                Text("\(amount, specifier: "%.2f")")
                                    .font(.system(.body, design: .monospaced))
                                    .fontWeight(.medium)
                                    .frame(width: 90, alignment: .trailing)
                            }
                        }
                    }
                    .padding()
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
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
    var icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Text("\(amount, specifier: "%.2f")")
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .foregroundColor(color == .primary ? .primary : color)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
