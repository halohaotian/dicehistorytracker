import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var diceStore: DiceStore
    @State private var showingClearAlert: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "1a1a2e")
                    .ignoresSafeArea()

                if diceStore.currentSession.rolls.isEmpty {
                    emptyState
                } else {
                    rollsList
                }
            }
            .navigationTitle("Roll History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !diceStore.currentSession.rolls.isEmpty {
                        Button("Clear All") {
                            showingClearAlert = true
                        }
                        .foregroundColor(.red)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        diceStore.saveCurrentSession()
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                    }
                }
            }
            .alert("Clear History", isPresented: $showingClearAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    diceStore.clearSession()
                }
            } message: {
                Text("Are you sure you want to clear all roll history?")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "dice")
                .font(.system(size: 64))
                .foregroundColor(.gray.opacity(0.5))

            Text("No Rolls Yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.gray)

            Text("Start rolling dice to see your history here")
                .font(.subheadline)
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }

    private var rollsList: some View {
        List {
            ForEach(diceStore.currentSession.rolls.reversed()) { roll in
                RollRowView(roll: roll)
                    .listRowBackground(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(hex: "16213e"))
                            .padding(.vertical, 4)
                    )
            }
            .onDelete(perform: deleteRoll)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func deleteRoll(at offsets: IndexSet) {
        let reversedOffsets = offsets.map { diceStore.currentSession.rolls.count - 1 - $0 }
        for index in reversedOffsets {
            diceStore.currentSession.rolls.remove(at: index)
        }
        diceStore.lastRoll = diceStore.currentSession.rolls.last
    }
}

struct RollRowView: View {
    let roll: DiceRoll

    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(diceColor.opacity(0.2))
                    .frame(width: 50, height: 50)

                Text(roll.diceType.emoji)
                    .font(.title2)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(roll.diceType.displayName)
                        .font(.headline)
                        .foregroundColor(.white)

                    if roll.modifier != 0 {
                        Text(roll.modifier > 0 ? "+\(roll.modifier)" : "\(roll.modifier)")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }

                    if roll.rollCount > 1 {
                        Text("x\(roll.rollCount)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }

                Text(formattedTime)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            Text("\(roll.totalResult)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(diceColor)

            if roll.isCriticalSuccess {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
            } else if roll.isCriticalFail {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.red)
            }
        }
        .padding(.vertical, 8)
    }

    private var diceColor: Color {
        if roll.isCriticalSuccess {
            return .yellow
        } else if roll.isCriticalFail {
            return .red
        } else {
            return .purple
        }
    }

    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        return formatter.string(from: roll.timestamp)
    }
}
