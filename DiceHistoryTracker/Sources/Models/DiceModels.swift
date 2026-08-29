import Foundation

enum DiceType: String, CaseIterable, Codable, Identifiable {
    case d4 = "D4"
    case d6 = "D6"
    case d8 = "D8"
    case d10 = "D10"
    case d12 = "D12"
    case d20 = "D20"
    case d100 = "D100"

    var id: String { rawValue }

    var sides: Int {
        switch self {
        case .d4: return 4
        case .d6: return 6
        case .d8: return 8
        case .d10: return 10
        case .d12: return 12
        case .d20: return 20
        case .d100: return 100
        }
    }

    var displayName: String {
        rawValue
    }

    var emoji: String {
        switch self {
        case .d4: return "▲"
        case .d6: return "⬡"
        case .d8: return "◈"
        case .d10: return "⬢"
        case .d12: return "⬣"
        case .d20: return "⬢"
        case .d100: return "%"
        }
    }
}

struct DiceRoll: Identifiable, Codable, Equatable {
    let id: UUID
    let diceType: DiceType
    let result: Int
    let timestamp: Date
    let modifier: Int
    let rollCount: Int

    init(diceType: DiceType, result: Int, modifier: Int = 0, rollCount: Int = 1) {
        self.id = UUID()
        self.diceType = diceType
        self.result = result
        self.timestamp = Date()
        self.modifier = modifier
        self.rollCount = rollCount
    }

    var totalResult: Int {
        result + modifier
    }

    var isCriticalSuccess: Bool {
        result == diceType.sides
    }

    var isCriticalFail: Bool {
        result == 1
    }
}

struct RollSession: Identifiable, Codable {
    let id: UUID
    var name: String
    var rolls: [DiceRoll]
    let createdAt: Date

    init(name: String = "Session") {
        self.id = UUID()
        self.name = name
        self.rolls = []
        self.createdAt = Date()
    }

    var totalRolls: Int {
        rolls.reduce(0) { $0 + $1.rollCount }
    }

    var averageResult: Double {
        guard !rolls.isEmpty else { return 0 }
        return Double(rolls.reduce(0) { $0 + $1.result }) / Double(rolls.count)
    }
}
