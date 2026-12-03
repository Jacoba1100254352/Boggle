//
//  BoggleUITests.swift
//  BoggleUITests
//
//  Created by Jacob Anderson on 11/3/23.
//

import XCTest

final class BoggleUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testGameScreenExposesCoreControls() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["Letterfen"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["newRoundButton"].exists)
        XCTAssertTrue(app.buttons["gameSettingsButton"].exists)
        XCTAssertTrue(app.textFields["wordInput"].exists)
        XCTAssertTrue(app.buttons["boardTile_0_0"].exists)
    }

    func testSetupProvidesPrivacySupportAndWordListCredits() throws {
        let app = XCUIApplication()
        app.launch()
        app.buttons["gameSettingsButton"].tap()

        let credits = app.buttons["wordListCredits"]
        let scroll = app.scrollViews.firstMatch
        for _ in 0..<9 where !credits.isHittable {
            scroll.swipeUp()
        }
        XCTAssertTrue(app.descendants(matching: .any)["privacyPolicyLink"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["supportLink"].exists)
        XCTAssertTrue(credits.isHittable)
        credits.tap()
        XCTAssertTrue(app.navigationBars["Word list credits"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Kevin Atkinson")).firstMatch.exists)
    }

    func testNumberedPathSupportsTappingBacktrackingAndDragging() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-boardSize", "5"]
        app.launch()

        let first = app.buttons["boardTile_0_0"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        for column in 0..<5 {
            app.buttons["boardTile_0_\(column)"].tap()
        }
        for column in (0..<5).reversed() {
            app.buttons["boardTile_1_\(column)"].tap()
        }
        let tenth = app.buttons["boardTile_1_0"]
        XCTAssertEqual(first.value as? String, "Selected, step 1")
        XCTAssertEqual(tenth.value as? String, "Selected, step 10")
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Ten-step path during play"
        attachment.lifetime = .keepAlways
        add(attachment)

        let ninth = app.buttons["boardTile_1_1"]
        ninth.tap()
        XCTAssertEqual(tenth.value as? String, "Not selected")
        XCTAssertEqual(ninth.value as? String, "Selected, step 9")

        app.buttons["clearWordButton"].tap()
        XCTAssertEqual(first.value as? String, "Not selected")
        let second = app.buttons["boardTile_0_1"]
        first.press(forDuration: 0.1, thenDragTo: second)
        XCTAssertEqual(first.value as? String, "Selected, step 1")
        XCTAssertEqual(second.value as? String, "Selected, step 2")
    }

    func testLandscapeBoardCanBeTracedFromCornerToCorner() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        let app = XCUIApplication()
        app.launchArguments += ["-boardSize", "5"]
        app.launch()

        let first = app.buttons["boardTile_0_0"]
        let last = app.buttons["boardTile_4_4"]
        XCTAssertTrue(last.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(app.frame.width, app.frame.height)
        XCTAssertTrue(first.isHittable)
        XCTAssertTrue(last.isHittable)
        XCTAssertTrue(app.frame.contains(first.frame))
        XCTAssertTrue(app.frame.contains(last.frame))
        XCTAssertTrue(app.textFields["wordInput"].isHittable)
        first.press(forDuration: 0.1, thenDragTo: last, withVelocity: .slow, thenHoldForDuration: 0)
        XCTAssertEqual(last.value as? String, "Selected, step 5")

        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = "Full board in landscape"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testInvalidTypedWordShowsInlineFeedback() throws {
        let app = XCUIApplication()
        app.launch()

        let wordInput = app.textFields["wordInput"]
        XCTAssertTrue(wordInput.waitForExistence(timeout: 5))
        wordInput.tap()
        wordInput.typeText("ZZZZZZ")
        app.buttons["submitWordButton"].tap()

        let message = app.descendants(matching: .any)["submissionMessage"]
        XCTAssertTrue(message.waitForExistence(timeout: 2))
    }

    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            // This measures how long it takes to launch your application.
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
}
