import Foundation
import SwiftUI
import Combine

final class DiceStore: ObservableObject {
    @Published var sessions: [RollSession] = []
    @Published var currentSession: RollSession = RollSession(name: "My Dice Session")
    @Published var lastRoll: DiceRoll?
    @Published var selectedDiceType: DiceType = .d20
    @Published var modifier: Int = 0
    @Published var rollCount: Int = 1
    @Published var showingResult: Bool = false

    private let diceRoller: DiceRollerProtocol
    private let persistenceKey = "DiceHistoryTracker.sessions"

    init(diceRoller: DiceRollerProtocol = DiceRoller.shared) {
        self.diceRoller = diceRoller
        loadSessions()
    }

    func rollDice() {
        let roll = diceRoller.roll(diceType: selectedDiceType, modifier: modifier, count: rollCount)
        lastRoll = roll
        currentSession.rolls.append(roll)
        showingResult = true
    }

    func clearLastRoll() {
        if !currentSession.rolls.isEmpty {
            currentSession.rolls.removeLast()
            lastRoll = currentSession.rolls.last
        }
        showingResult = false
    }

    func clearSession() {
        currentSession = RollSession(name: currentSession.name)
        lastRoll = nil
        showingResult = false
    }

    func saveCurrentSession() {
        if !currentSession.rolls.isEmpty {
            if let index = sessions.firstIndex(where: { $0.id == currentSession.id }) {
                sessions[index] = currentSession
            } else {
                sessions.append(currentSession)
            }
            persistSessions()
        }
    }

    func deleteSession(_ session: RollSession) {
        sessions.removeAll { $0.id == session.id }
        persistSessions()
    }

    func loadSession(_ session: RollSession) {
        currentSession = session
        lastRoll = session.rolls.last
        showingResult = session.rolls.last != nil
    }

    func createNewSession(name: String) {
        saveCurrentSession()
        currentSession = RollSession(name: name)
        lastRoll = nil
        showingResult = false
    }

    private func persistSessions() {
        if let encoded = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(encoded, forKey: persistenceKey)
        }
    }

    private func loadSessions() {
        if let data = UserDefaults.standard.data(forKey: persistenceKey),
           let decoded = try? JSONDecoder().decode([RollSession].self, from: data) {
            sessions = decoded
        }
    }

    var totalRolls: Int {
        currentSession.totalRolls
    }

    var averageResult: Double {
        currentSession.averageResult
    }

    var criticalSuccesses: Int {
        currentSession.rolls.filter { $0.isCriticalSuccess }.count
    }

    var criticalFailures: Int {
        currentSession.rolls.filter { $0.isCriticalFail }.count
    }
}
