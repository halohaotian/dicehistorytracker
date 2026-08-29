import SwiftUI

struct ContentView: View {
    @EnvironmentObject var diceStore: DiceStore
    @State private var selectedTab: Tab = .roller
    @State private var showingSessionList: Bool = false

    enum Tab: String, CaseIterable {
        case roller = "Roller"
        case history = "History"
        case stats = "Stats"
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DiceRollerView()
                .tabItem {
                    Label("Roll", systemImage: "dice.fill")
                }
                .tag(Tab.roller)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }
                .tag(Tab.history)

            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                .tag(Tab.stats)
        }
        .tint(Color.purple)
        .preferredColorScheme(.dark)
        .task {
            let args = ProcessInfo.processInfo.arguments
            if let idx = args.firstIndex(of: "-dicehistorytracker-route"), idx + 1 < args.count {
                let host = args[idx + 1]
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    switch host {
                    case "roller": selectedTab = .roller
                    case "history": selectedTab = .history
                    case "stats": selectedTab = .stats
                    default: break
                    }
                }
            }
        }
    }
}
