//
//  SwanUIKitUITests.swift
//  SwanUIKitDemo
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import XCTest

final class SwanUIKitUITests: XCTestCase {
    @MainActor
    func testRootContainerSizesAnEmbeddedViewToTheWindow() {
        let app = XCUIApplication()
        app.launchArguments.append("--test-root-container-layout")
        app.launch()

        let window = app.windows.firstMatch
        let content = window.descendants(matching: .any)["root-container-content"]
        XCTAssertTrue(content.waitForExistence(timeout: 5))
        XCTAssertEqual(content.frame, window.frame)
    }

    @MainActor
    func testPaddedFieldAcceptsTextEnteredByTappingInTheInset() {
        let app = XCUIApplication()
        app.launch()

        let padding = app.staticTexts["Padding Geometry"]
        XCTAssertTrue(padding.waitForExistence(timeout: 5))
        padding.tap()

        let field = app.textFields["inset-field"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: 8, dy: field.frame.height / 2))
            .tap()
        field.typeText("swan")

        XCTAssertEqual(field.value as? String, "swan")
    }

    @MainActor
    func testScreenEdgeSwipesSwitchTabsAndStopAtTheEnds() {
        let app = XCUIApplication()
        app.launch()

        let features = app.tabBars.buttons["Features"]
        let images = app.tabBars.buttons["Images"]
        let controls = app.tabBars.buttons["Controls"]
        XCTAssertTrue(features.waitForExistence(timeout: 5))

        dragFromEdge(in: app, fromRight: false)
        XCTAssertTrue(features.isSelected)
        dragFromEdge(in: app, fromRight: true)
        XCTAssertTrue(images.isSelected)
        dragFromEdge(in: app, fromRight: true)
        XCTAssertTrue(controls.isSelected)
        dragFromEdge(in: app, fromRight: true)
        XCTAssertTrue(controls.isSelected)
        dragFromEdge(in: app, fromRight: false)
        XCTAssertTrue(images.isSelected)
        dragFromEdge(in: app, fromRight: false)
        XCTAssertTrue(features.isSelected)
    }

    @MainActor
    func testSelectedTransitionSurvivesTabTapsAndEdgeSwipes() {
        let app = XCUIApplication()
        app.launch()

        let controls = app.tabBars.buttons["Controls"]
        let images = app.tabBars.buttons["Images"]
        XCTAssertTrue(controls.waitForExistence(timeout: 5))
        controls.tap()

        let transitions = app.buttons["Tab transition"]
        XCTAssertTrue(transitions.waitForExistence(timeout: 5))
        XCTAssertEqual(transitions.value as? String, "Slide")

        for title in ["Cover", "Remove", "Parallax", "Slide & Fade"] {
            transitions.tap()
            app.buttons[title].tap()
            XCTAssertEqual(transitions.value as? String, title)

            dragFromEdge(in: app, fromRight: false)
            XCTAssertTrue(images.isSelected)

            controls.tap()
            XCTAssertTrue(transitions.waitForExistence(timeout: 5))
            XCTAssertEqual(transitions.value as? String, title)
        }
    }

    @MainActor
    func testShadowAppearanceCanBeChangedOnTheShowcase() {
        let app = XCUIApplication()
        app.launch()

        let shadows = app.staticTexts["Adaptive Shadows"]
        XCTAssertTrue(shadows.waitForExistence(timeout: 5))
        shadows.tap()

        let appearance = app.segmentedControls["Shadow appearance"]
        XCTAssertTrue(appearance.waitForExistence(timeout: 5))
        XCTAssertTrue(appearance.buttons["Window"].isSelected)

        for title in ["Dark", "Light", "Window"] {
            let option = appearance.buttons[title]
            option.tap()
            XCTAssertTrue(option.isSelected)
            XCTAssertTrue(app.navigationBars["Adaptive Shadows"].exists)
        }
    }

    @MainActor
    func testShadowSpreadSliderUpdatesItsValueLabel() {
        let app = XCUIApplication()
        app.launch()

        let shadows = app.staticTexts["Adaptive Shadows"]
        XCTAssertTrue(shadows.waitForExistence(timeout: 5))
        shadows.tap()

        let appearance = app.segmentedControls["Shadow appearance"]
        appearance.buttons["Dark"].tap()
        let slider = app.sliders["Shadow spread"]
        let value = app.staticTexts["Spread value"]
        XCTAssertEqual(value.label, "7 pt")

        slider.adjust(toNormalizedSliderPosition: 1)
        XCTAssertEqual(value.label, "12 pt")
        XCTAssertEqual(slider.value as? String, "12 pt")

        appearance.buttons["Light"].tap()
        XCTAssertEqual(value.label, "0 pt")
        slider.adjust(toNormalizedSliderPosition: 0.5)
        XCTAssertEqual(value.label, "6 pt")

        appearance.buttons["Dark"].tap()
        XCTAssertEqual(value.label, "12 pt")
        appearance.buttons["Light"].tap()
        XCTAssertEqual(value.label, "6 pt")
    }

    @MainActor
    func testShadowSlidersKeepSeparateOverridesForEachTheme() {
        let app = XCUIApplication()
        app.launch()

        let shadows = app.staticTexts["Adaptive Shadows"]
        XCTAssertTrue(shadows.waitForExistence(timeout: 5))
        shadows.tap()

        let appearance = app.segmentedControls["Shadow appearance"]
        appearance.buttons["Dark"].tap()

        let radius = app.sliders["Blur radius"]
        let offset = app.sliders["Vertical offset"]
        let opacity = app.sliders["Opacity"]
        XCTAssertEqual(radius.value as? String, "5 pt")
        XCTAssertEqual(offset.value as? String, "0 pt")
        XCTAssertEqual(opacity.value as? String, "25%")

        radius.adjust(toNormalizedSliderPosition: 1)
        offset.adjust(toNormalizedSliderPosition: 0)
        opacity.adjust(toNormalizedSliderPosition: 1)

        appearance.buttons["Light"].tap()
        XCTAssertEqual(radius.value as? String, "8 pt")
        XCTAssertEqual(offset.value as? String, "4 pt")
        XCTAssertEqual(opacity.value as? String, "50%")
        XCTAssertEqual(app.sliders["Shadow spread"].value as? String, "0 pt")

        appearance.buttons["Dark"].tap()
        XCTAssertEqual(radius.value as? String, "30 pt")
        XCTAssertEqual(offset.value as? String, "-16 pt")
        XCTAssertEqual(opacity.value as? String, "100%")
        XCTAssertEqual(app.staticTexts["Blur radius value"].label, "30 pt")
        XCTAssertEqual(app.staticTexts["Vertical offset value"].label, "-16 pt")
        XCTAssertEqual(app.staticTexts["Opacity value"].label, "100%")
        XCTAssertEqual(app.sliders["Shadow spread"].value as? String, "7 pt")
    }

    @MainActor
    func testAlertConfirmationAndActionSheetReset() {
        let app = XCUIApplication()
        app.launch()

        let alerts = app.staticTexts["Alerts & Actions"]
        XCTAssertTrue(alerts.waitForExistence(timeout: 5))
        alerts.tap()
        app.buttons["Present System Alert"].tap()
        app.alerts["Confirm Action"].buttons["Confirm"].tap()
        XCTAssertTrue(app.staticTexts["Confirmed"].exists)

        app.buttons["Present Action Sheet"].tap()
        app.sheets["Reset Preview"].buttons["Reset"].tap()
        XCTAssertTrue(app.staticTexts["No action yet"].exists)
    }

    @MainActor
    func testImagePreviewUpdatesWhenScalingAndBackgroundChange() {
        let app = XCUIApplication()
        app.launch()

        let images = app.tabBars.buttons["Images"]
        XCTAssertTrue(images.waitForExistence(timeout: 5))
        images.tap()

        let preview = app.images["Processed image"]
        XCTAssertTrue(preview.waitForExistence(timeout: 5))
        XCTAssertEqual(preview.value as? String, "Transparent background")

        app.buttons["Stretch"].tap()
        XCTAssertTrue(app.staticTexts["240 × 128 pt"].exists)

        app.switches["Solid background"].tap()
        XCTAssertEqual(preview.value as? String, "Solid background")
    }

    @MainActor
    private func dragFromEdge(in app: XCUIApplication, fromRight: Bool) {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: fromRight ? 0.99 : 0.01, dy: 0.55))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: fromRight ? 0.2 : 0.8, dy: 0.55))
        start.press(forDuration: 0.01, thenDragTo: end, withVelocity: .fast, thenHoldForDuration: 0)
    }
}
