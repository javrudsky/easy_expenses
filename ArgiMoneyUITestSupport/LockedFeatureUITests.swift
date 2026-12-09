import XCTest

/// Paywall tests. The paywall exists in both editions, so this file is compiled into
/// both UI test targets and these tests run on Community and on Premium.
final class LockedFeatureUITests: XCTestCase {

    @MainActor
    func test_REP_012_locked_cash_flow_report_displays_premium_gate() {
        let app = TestAppLauncher.launch(fixture: .november)
        defer { app.terminate() }
        let reports = ReportsPage(app: app)
        reports.open()
        let report = reports.report("cash-flow-analysis")
        XCTAssertTrue(UIWait.exists(report))
        report.tap()

        XCTAssertTrue(UIWait.exists(app.staticTexts["Premium Report"]))
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Unlock")).firstMatch.exists)
    }

    @MainActor
    func test_CAT_010_locked_category_module_presents_premium_gate_without_mutation() {
        let app = TestAppLauncher.launch(fixture: .november)
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Expense Categories"].tap()

        XCTAssertTrue(UIWait.exists(app.staticTexts["Preview"]))
        XCTAssertTrue(UIWait.exists(app.staticTexts["Expense Categories"]))
        XCTAssertFalse(app.buttons["Add Category"].exists)
    }
}
