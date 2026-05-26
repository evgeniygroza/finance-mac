import SwiftUI

struct GoalsView: View {
    @EnvironmentObject var store: FinanceStore
    @State private var showingAddGoal = false
    @State private var showingContribute = false
    @State private var selectedGoalForContribution: Goal?

    var body: some View {
        VStack {
            List(store.goals) { goal in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(goal.name)
                            .font(.headline)
                        Spacer()
                        Text("\(goal.savedAmount, specifier: "%.2f") / \(goal.targetAmount, specifier: "%.2f")")
                            .foregroundColor(.secondary)
                    }

                    ProgressView(value: goal.progress)
                        .progressViewStyle(LinearProgressViewStyle())

                    HStack {
                        Spacer()
                        Button("Contribute") {
                            selectedGoalForContribution = goal
                            showingContribute = true
                        }
                        .buttonStyle(.link)
                    }
                }
                .padding(.vertical, 8)
            }
            .listStyle(.inset)
        }
        .toolbar {
            ToolbarItem {
                Button(action: { showingAddGoal = true }) {
                    Label("Add Goal", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddGoal) {
            AddGoalSheet(isPresented: $showingAddGoal)
                .environmentObject(store)
        }
        .sheet(item: $selectedGoalForContribution) { goal in
            ContributeSheet(isPresented: $showingContribute, goal: goal)
                .environmentObject(store)
        }
    }
}

struct AddGoalSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var store: FinanceStore

    @State private var name = ""
    @State private var targetAmount = ""

    var body: some View {
        VStack {
            Text("Add New Goal")
                .font(.headline)
                .padding()

            TextField("Goal Name", text: $name)
                .textFieldStyle(.roundedBorder)
                .padding()

            TextField("Target Amount", text: $targetAmount)
                .textFieldStyle(.roundedBorder)
                .padding()

            HStack {
                Button("Cancel") { isPresented = false }
                Button("Add") {
                    if let target = Double(targetAmount), !name.isEmpty {
                        store.addGoal(name: name, targetAmount: target)
                        isPresented = false
                    }
                }
                .keyboardShortcut(.defaultAction)
            }
            .padding()
        }
        .frame(width: 300, height: 250)
    }
}

struct ContributeSheet: View {
    @Binding var isPresented: Bool
    var goal: Goal
    @EnvironmentObject var store: FinanceStore

    @State private var amount = ""

    var body: some View {
        VStack {
            Text("Contribute to \(goal.name)")
                .font(.headline)
                .padding()

            TextField("Amount", text: $amount)
                .textFieldStyle(.roundedBorder)
                .padding()

            HStack {
                Button("Cancel") {
                    isPresented = false
                    // Workaround to reset the item selection state if needed
                }
                Button("Contribute") {
                    if let amountVal = Double(amount) {
                        store.contributeToGoal(goalID: goal.id, amount: amountVal)
                        isPresented = false
                    }
                }
                .keyboardShortcut(.defaultAction)
            }
            .padding()
        }
        .frame(width: 300, height: 200)
    }
}
