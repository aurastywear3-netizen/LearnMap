import XCTest

final class LearnMapAppUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testLaunchShowsWeekOneWorkspaceShell() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["LearnMap"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.staticTexts["No Project Selected"].waitForExistence(timeout: 2))
    }
}
