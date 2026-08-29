import SwiftUI

@main
struct DiceHistoryTrackerApp: App {
    @StateObject private var diceStore = DiceStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(diceStore)
        }
    }
}
