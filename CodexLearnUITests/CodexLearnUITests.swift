import XCTest

final class CodexLearnUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testOnboardingFlow() throws {
        let app = XCUIApplication()
        app.launch()

        // Verify onboarding is shown on first launch
        XCTAssertTrue(app.staticTexts["Learn Anything"].exists)
        XCTAssertTrue(app.buttons["Next"].exists)
    }

    @MainActor
    func testLoginViewElements() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--skip-onboarding"]
        app.launch()

        // Verify login form elements exist
        XCTAssertTrue(app.staticTexts["CodexLearn"].exists)
    }
}
