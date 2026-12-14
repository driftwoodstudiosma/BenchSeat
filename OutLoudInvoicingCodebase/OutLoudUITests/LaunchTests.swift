import XCTest

final class LaunchTests: XCTestCase {
    @MainActor
    func testLaunchShowsDocuments() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.navigationBars["Documents"].waitForExistence(timeout: 10))
    }
}
