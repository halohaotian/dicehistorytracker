import Foundation

protocol DiceRollerProtocol {
    func roll(diceType: DiceType, modifier: Int, count: Int) -> DiceRoll
    func generateRandomNumbers(count: Int, max: Int) -> [Int]
}

final class DiceRoller: DiceRollerProtocol {
    static let shared = DiceRoller()

    private init() {}

    func roll(diceType: DiceType, modifier: Int = 0, count: Int = 1) -> DiceRoll {
        let results = generateRandomNumbers(count: count, max: diceType.sides)
        let total = results.reduce(0, +)
        return DiceRoll(diceType: diceType, result: total, modifier: modifier, rollCount: count)
    }

    func generateRandomNumbers(count: Int, max: Int) -> [Int] {
        guard count > 0, max > 0 else { return [] }
        return (0..<count).map { _ in Int.random(in: 1...max) }
    }
}

final class MockDiceRoller: DiceRollerProtocol {
    var mockResult: Int = 1
    var shouldReturnCriticalSuccess: Bool = false
    var shouldReturnCriticalFail: Bool = false
    private var callCount = 0

    func roll(diceType: DiceType, modifier: Int = 0, count: Int = 1) -> DiceRoll {
        callCount += 1
        if shouldReturnCriticalSuccess {
            return DiceRoll(diceType: diceType, result: diceType.sides, modifier: modifier, rollCount: count)
        }
        if shouldReturnCriticalFail {
            return DiceRoll(diceType: diceType, result: 1, modifier: modifier, rollCount: count)
        }
        return DiceRoll(diceType: diceType, result: mockResult, modifier: modifier, rollCount: count)
    }

    func generateRandomNumbers(count: Int, max: Int) -> [Int] {
        return Array(repeating: mockResult, count: count)
    }

    func reset() {
        mockResult = 1
        shouldReturnCriticalSuccess = false
        shouldReturnCriticalFail = false
        callCount = 0
    }
}
