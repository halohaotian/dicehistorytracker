import XCTest

final class DiceHistoryTrackerDeepLinkUITests: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    // MARK: - Cold Launch Tests

    func testColdLaunchShowsFirstTab() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.tabBars.buttons["Roll"].waitForExistence(timeout: 20))
    }

    func testTabBarButtonsExist() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.tabBars.firstMatch.waitForExistence(timeout: 20))
        XCTAssertTrue(app.tabBars.buttons["Roll"].exists)
        XCTAssertTrue(app.tabBars.buttons["History"].exists)
        XCTAssertTrue(app.tabBars.buttons["Stats"].exists)
    }

    func testAppStaysRunning() {
        let app = XCUIApplication()
        app.launch()
        _ = app.wait(for: .runningForeground, timeout: 15)
        sleep(3)
        XCTAssertEqual(app.state, .runningForeground)
    }

    // MARK: - Deep Link Tests

    func testDeepLinkToRoller() {
        let app = XCUIApplication()
        app.launchArguments = ["-dicehistorytracker-route", "roller"]
        app.launch()
        let tab = app.tabBars.buttons["Roll"]
        XCTAssertTrue(tab.waitForExistence(timeout: 20))
        XCTAssertTrue(tab.isSelected)
    }

    func testDeepLinkToHistory() {
        let app = XCUIApplication()
        app.launchArguments = ["-dicehistorytracker-route", "history"]
        app.launch()
        let tab = app.tabBars.buttons["History"]
        XCTAssertTrue(tab.waitForExistence(timeout: 20))
        XCTAssertTrue(tab.isSelected)
    }

    func testDeepLinkToStats() {
        let app = XCUIApplication()
        app.launchArguments = ["-dicehistorytracker-route", "stats"]
        app.launch()
        let tab = app.tabBars.buttons["Stats"]
        XCTAssertTrue(tab.waitForExistence(timeout: 20))
        XCTAssertTrue(tab.isSelected)
    }
}
