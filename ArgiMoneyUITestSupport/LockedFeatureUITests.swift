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

    @MainActor
    func test_ACC_009_transaction_form_hides_account_without_accounts_module() {
        let app = TestAppLauncher.launch(fixture: .november)
        defer { app.terminate() }
        TransactionsPage(app: app).open()
        XCTAssertTrue(UIWait.exists(app.descendants(matching: .any)["transactions.dataReady"]))
        app.buttons["add-transaction"].tap()

        let editor = TransactionEditorPage(app: app)
        XCTAssertTrue(UIWait.exists(editor.amount))
        XCTAssertFalse(app.buttons["transaction-account"].exists)
        XCTAssertFalse(app.staticTexts["Account"].exists)

        editor.amount.tap()
        editor.amount.typeText("100")
        XCTAssertTrue(editor.saveButton.isEnabled)
    }
}
