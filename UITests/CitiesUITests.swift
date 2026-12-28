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

    func testFindsCitiesByNameAndCountry() {
        let app = XCUIApplication()
        app.launch()
        let search = app.textFields["search"]
        XCTAssertTrue(search.waitForExistence(timeout: 30))
        for (text, city) in [
            ("Bremen", "Bremen"), ("Germany", "Bremen"), ("Haifa", "Haifa"),
            ("Israel", "Haifa"), ("bremen, germany", "Bremen"),
        ] {
            search.tap()
            search.typeText(text)
            XCTAssertTrue(app.buttons["add \(city)"].waitForExistence(timeout: 10), "\(text) should find \(city)")
            search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: text.count))
        }
    }
}
