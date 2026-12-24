import XCTest

final class CitiesUITests: XCTestCase {
    func testAddAndRemoveCityAndKeepItAfterRelaunch() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.staticTexts["4 of 12 cities"].waitForExistence(timeout: 30))

        let search = app.textFields["search"]
        search.tap()
        search.typeText("Sao Paulo")
        let add = app.buttons["add S\u{E3}o Paulo"]
        XCTAssertTrue(add.waitForExistence(timeout: 10))
        add.tap()
        XCTAssertTrue(app.staticTexts["5 of 12 cities"].waitForExistence(timeout: 10))

        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["5 of 12 cities"].waitForExistence(timeout: 30))

        app.buttons["Remove Tokyo"].tap()
        XCTAssertTrue(app.staticTexts["4 of 12 cities"].waitForExistence(timeout: 10))
    }
}
