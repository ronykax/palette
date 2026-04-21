import XCTest

final class LauncherFlowUITests: XCTestCase {
    func testSearchAndOpenDemoCommand() {
        let app = XCUIApplication()
        app.launch()

        let searchField = app.textFields["Search for commands"]
        XCTAssertTrue(searchField.waitForExistence(timeout: 2))

        searchField.click()
        searchField.typeText("Grid")
        app.typeText("\r")

        XCTAssertTrue(app.buttons["Back"].waitForExistence(timeout: 2))
    }
}
