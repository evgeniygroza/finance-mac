import SwiftUI

@main
struct FinanceTrackerApp: App {
    @StateObject private var store = FinanceStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.light) // светлая тема по умолчанию
                .onAppear {
                    store.loadMockData() // Загрузка начальных данных для демонстрации
                }
        }
        .windowStyle(HiddenTitleBarWindowStyle())
    }
}
