import SwiftUI

struct GoalsView: View {
    @EnvironmentObject var store: FinanceStore
    @State private var showingAddGoal = false
    @State private var goalToEdit: Goal?
    @State private var goalToContribute: Goal?

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 300))], spacing: 20) {
                ForEach(store.goals) { goal in
                    GoalCardView(
                        goal: goal,
                        onContribute: { goalToContribute = goal },
                        onEdit: { goalToEdit = goal },
                        onDelete: { store.deleteGoal(id: goal.id) }
                    )
                }
            }
            .padding()
        }
        .toolbar {
            ToolbarItem {
                Button(action: { showingAddGoal = true }) {
                    Label("Add Goal", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddGoal) {
            GoalFormSheet()
                .environmentObject(store)
        }
        .sheet(item: $goalToEdit) { goal in
            GoalFormSheet(editingGoal: goal)
                .environmentObject(store)
        }
        .sheet(item: $goalToContribute) { goal in
            ContributeSheet(goal: goal)
                .environmentObject(store)
        }
    }
}

struct GoalCardView: View {
    var goal: Goal
    var onContribute: () -> Void
    var onEdit: () -> Void
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(goal.name)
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

            HStack(alignment: .bottom) {
                Text("\(goal.savedAmount, specifier: "%.2f")")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(goal.progress >= 1.0 ? .green : .primary)
                Text("/ \(goal.targetAmount, specifier: "%.2f")")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 4)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.secondary.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)

                    Rectangle()
                        .fill(goal.progress >= 1.0 ? Color.green : Color.accentColor)
                        .frame(width: geometry.size.width * CGFloat(goal.progress), height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)

            HStack {
                Text("\(Int(goal.progress * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Button("Contribute", action: onContribute)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct GoalFormSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var store: FinanceStore

    var editingGoal: Goal?

    @State private var name = ""
    @State private var targetAmount = ""

    var body: some View {
        VStack {
            Text(editingGoal == nil ? "Add New Goal" : "Edit Goal")
                .font(.headline)
                .padding()

            Form {
                TextField("Goal Name", text: $name)
                TextField("Target Amount", text: $targetAmount)
            }
            .padding()

            HStack {
                Button("Cancel") { dismiss() }
                Button(editingGoal == nil ? "Add" : "Save") {
                    if let target = Double(targetAmount), !name.isEmpty {
                        if let goal = editingGoal {
                            store.updateGoal(id: goal.id, newName: name, newTarget: target)
                        } else {
                            store.addGoal(name: name, targetAmount: target)
                        }
                        dismiss()
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(name.isEmpty || targetAmount.isEmpty)
            }
            .padding()
        }
        .frame(width: 300, height: 200)
        .onAppear {
            if let goal = editingGoal {
                name = goal.name
                targetAmount = String(goal.targetAmount)
            }
        }
    }
}

struct ContributeSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var store: FinanceStore
    var goal: Goal

    @State private var amount = ""
    @State private var selectedAccountID: UUID?

    var body: some View {
        VStack {
            Text("Contribute to \(goal.name)")
                .font(.headline)
                .padding()

            Form {
                if !store.accounts.isEmpty {
                    Picker("From Account", selection: $selectedAccountID) {
                        Text("None (External)").tag(UUID?.none)
                        ForEach(store.accounts) { account in
                            Text(account.name).tag(account.id as UUID?)
                        }
                    }
                }
                TextField("Amount", text: $amount)
            }
            .padding()

            HStack {
                Button("Cancel") { dismiss() }
                Button("Contribute") {
                    if let amountVal = Double(amount) {
                        store.contributeToGoal(goalID: goal.id, amount: amountVal)
                        // If an account is selected, deduct from it as a transaction
                        if let accountID = selectedAccountID, let tag = store.tags.first(where: { $0.name == "Personal" } ) ?? store.tags.first {
                             store.addTransaction(accountID: accountID, amount: amountVal, tag: tag, justification: "Contribution to \(goal.name)", isExpense: true)
                        }
                        dismiss()
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(amount.isEmpty)
            }
            .padding()
        }
        .frame(width: 350, height: 220)
        .onAppear {
            selectedAccountID = store.accounts.first?.id
        }
    }
}
