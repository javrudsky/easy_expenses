import XCTest

/// UI acceptance tests for features that only exist in ArgiMoneyPremium. Tests for
/// features shared by both editions run against Community, in ArgiMoneyUITests.
final class PremiumFeatureUITests: XCTestCase {

    // MARK: - Reports

    @MainActor
    func test_REP_008_unlocked_cash_flow_report_displays_chart_and_net_value() {
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: ["com.argimoney.report.cashflow"])
        defer { app.terminate() }
        let reports = ReportsPage(app: app)
        reports.open()
        reports.report("cash-flow-analysis").tap()

        XCTAssertTrue(UIWait.exists(app.staticTexts["Cash Flow Over Time"]))
        XCTAssertTrue(UIWait.exists(app.staticTexts["Net Cash Flow"]))
    }

    @MainActor
    func test_REP_009_unlocked_spending_trends_report_shows_period_summaries() {
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: ["com.argimoney.report.spendingtrends"])
        defer { app.terminate() }
        let reports = ReportsPage(app: app)
        reports.open()
        reports.report("spending-trends").tap()

        XCTAssertTrue(UIWait.exists(app.staticTexts["Spending Over Time"]))
        XCTAssertTrue(UIWait.exists(app.staticTexts["Period Breakdown"]))
    }

    @MainActor
    func test_REP_010_unlocked_account_analysis_report_shows_accounts_and_activity() {
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: ["com.argimoney.report.accountanalysis"])
        defer { app.terminate() }
        let reports = ReportsPage(app: app)
        reports.open()
        reports.report("account-analysis").tap()

        XCTAssertTrue(UIWait.exists(app.staticTexts["By Account"]))
        XCTAssertTrue(UIWait.exists(app.staticTexts["Account Activity"]))
    }

    // MARK: - Categories

    /// Importing changes categories from another tab, as creating one here does.
    @MainActor
    func test_CAT_013_recording_uses_categories_added_after_launch() {
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: ["com.argimoney.module.categories"],
                                         transcript: "I spent 2500 on Pets")
        defer { app.terminate() }
        XCTAssertTrue(UIWait.exists(app.descendants(matching: .any)["home.recordButton"]))
        app.tabBars.buttons["More"].tap()
        app.buttons["Expense Categories"].tap()
        let add = app.buttons["Add Category"]
        XCTAssertTrue(UIWait.exists(add))
        add.tap()
        let name = app.textFields["categoryEditor.nameField"]
        XCTAssertTrue(UIWait.exists(name))
        name.tap()
        name.typeText("Pets")
        app.buttons["categoryEditor.saveButton"].tap()
        XCTAssertTrue(UIWait.exists(app.staticTexts["Pets"]))

        app.tabBars.buttons["Record"].tap()
        let recordButton = app.descendants(matching: .any)["home.recordButton"]
        XCTAssertTrue(UIWait.exists(recordButton))
        recordButton.press(forDuration: 1.2)

        XCTAssertTrue(UIWait.exists(app.textFields["transaction-amount"]))
        XCTAssertTrue(UIWait.exists(app.buttons["Pets"]))
    }

    @MainActor
    func test_CAT_002_create_custom_category_with_categories_entitlement() {
        let categoryProduct = "com.argimoney.module.categories"
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: [categoryProduct])
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Expense Categories"].tap()
        let add = app.buttons["Add Category"]
        XCTAssertTrue(UIWait.exists(add))
        add.tap()

        let name = app.textFields["categoryEditor.nameField"]
        XCTAssertTrue(UIWait.exists(name))
        name.tap()
        name.typeText("Pets")
        app.buttons["categoryEditor.saveButton"].tap()

        XCTAssertTrue(UIWait.exists(app.staticTexts["Pets"]))
    }

    @MainActor
    func test_CAT_003_rename_existing_category() {
        let categoryProduct = "com.argimoney.module.categories"
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: [categoryProduct])
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Expense Categories"].tap()
        let foodID = "00000000-0000-0000-0000-000000000101"
        let row = app.descendants(matching: .any)["categories.row.\(foodID)"]
        XCTAssertTrue(UIWait.exists(row))
        row.tap()

        let name = app.textFields["categoryEditor.nameField"]
        XCTAssertTrue(UIWait.exists(name))
        name.tap()
        name.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 40))
        name.typeText("Pet Care")
        app.buttons["categoryEditor.saveButton"].tap()

        XCTAssertTrue(UIWait.exists(app.staticTexts["Pet Care"]))
    }

    @MainActor
    func test_CAT_011_search_filters_categories_by_name() {
        let app = TestAppLauncher.launch(fixture: .empty,
                                         ownedProducts: ["com.argimoney.module.categories"])
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Expense Categories"].tap()
        let food = app.descendants(matching: .any)["categories.row.00000000-0000-0000-0000-000000000101"]
        let transport = app.descendants(matching: .any)["categories.row.00000000-0000-0000-0000-000000000102"]
        XCTAssertTrue(UIWait.exists(food))
        XCTAssertTrue(UIWait.exists(transport))

        let search = app.textFields["categories.list.searchField"]
        XCTAssertTrue(UIWait.exists(search))
        search.tap()
        search.typeText("tra")

        XCTAssertTrue(UIWait.exists(transport))
        XCTAssertTrue(food.waitForNonExistence(timeout: UIWait.timeout))

        search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 3))
        XCTAssertTrue(UIWait.exists(food))
        XCTAssertTrue(UIWait.exists(transport))
    }

    @MainActor
    func test_CAT_012_delete_while_filtered_removes_the_swiped_category() {
        let app = TestAppLauncher.launch(fixture: .empty,
                                         ownedProducts: ["com.argimoney.module.categories"])
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Expense Categories"].tap()
        let food = app.descendants(matching: .any)["categories.row.00000000-0000-0000-0000-000000000101"]
        let transport = app.descendants(matching: .any)["categories.row.00000000-0000-0000-0000-000000000102"]
        XCTAssertTrue(UIWait.exists(food))

        // Transport is second in the full list but first in the filtered one.
        let search = app.textFields["categories.list.searchField"]
        search.tap()
        search.typeText("Transport")
        XCTAssertTrue(UIWait.exists(transport))
        transport.swipeLeft()
        let delete = app.buttons["Delete"].firstMatch
        XCTAssertTrue(UIWait.exists(delete))
        delete.tap()
        XCTAssertTrue(transport.waitForNonExistence(timeout: UIWait.timeout))

        search.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 9))
        XCTAssertTrue(UIWait.exists(food))
        XCTAssertFalse(transport.exists)
    }

    // MARK: - Accounts

    @MainActor
    func test_ACC_010_recorded_transaction_lists_accounts_with_accounts_module() {
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: ["com.argimoney.module.accounts"],
                                         transcript: "I spent 2500 on Food")
        defer { app.terminate() }
        let recordButton = app.descendants(matching: .any)["home.recordButton"]
        XCTAssertTrue(UIWait.exists(recordButton))
        recordButton.press(forDuration: 1.2)

        let account = app.buttons["transaction-account"]
        XCTAssertTrue(UIWait.exists(account))
        account.tap()
        XCTAssertTrue(UIWait.exists(app.buttons["Bank"]))
        XCTAssertTrue(app.buttons["Wallet"].exists)
    }

    @MainActor
    func test_VAL_001_blank_account_name_cannot_be_saved() {
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: ["com.argimoney.module.accounts"])
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Accounts"].tap()
        let add = app.buttons["Add Account"]
        XCTAssertTrue(UIWait.exists(add))
        add.tap()

        let name = app.textFields["accountEditor.nameField"]
        let save = app.buttons["accountEditor.saveButton"]
        XCTAssertTrue(UIWait.exists(name))
        XCTAssertFalse(save.isEnabled)
        name.tap()
        name.typeText("   ")
        XCTAssertFalse(save.isEnabled)
    }

    @MainActor
    func test_ACC_001_account_module_shows_seeded_accounts() {
        let accountProduct = "com.argimoney.module.accounts"
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: [accountProduct])
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Accounts"].tap()

        XCTAssertTrue(UIWait.exists(app.staticTexts["Cash"]))
        XCTAssertTrue(UIWait.exists(app.staticTexts["Bank"]))
        XCTAssertTrue(UIWait.exists(app.staticTexts["Wallet"]))
    }

    @MainActor
    func test_ACC_002_create_account_with_accounts_module_entitlement() {
        let accountProduct = "com.argimoney.module.accounts"
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: [accountProduct])
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Accounts"].tap()
        let add = app.buttons["Add Account"]
        XCTAssertTrue(UIWait.exists(add))
        add.tap()

        let name = app.textFields["accountEditor.nameField"]
        XCTAssertTrue(UIWait.exists(name))
        name.tap()
        name.typeText("Savings")
        app.buttons["accountEditor.saveButton"].tap()

        XCTAssertTrue(UIWait.exists(app.staticTexts["Savings"]))
    }

    @MainActor
    func test_ACC_005_deleting_account_used_by_transactions_reports_error() {
        let accountProduct = "com.argimoney.module.accounts"
        let app = TestAppLauncher.launch(fixture: .november,
                                         ownedProducts: [accountProduct])
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Accounts"].tap()
        let bankID = "00000000-0000-0000-0000-000000000202"
        let bankRow = app.descendants(matching: .any)["accounts.row.\(bankID)"]
        XCTAssertTrue(UIWait.exists(bankRow))
        bankRow.swipeLeft()
        let delete = app.buttons["Delete"].firstMatch
        XCTAssertTrue(UIWait.exists(delete))
        delete.tap()

        XCTAssertTrue(UIWait.exists(app.alerts["Unable to complete"]))
        XCTAssertTrue(UIWait.exists(app.staticTexts["Bank"]))
    }

    @MainActor
    func test_ACC_006_search_filters_accounts_by_name() {
        let app = TestAppLauncher.launch(fixture: .empty,
                                         ownedProducts: ["com.argimoney.module.accounts"])
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Accounts"].tap()
        let cash = app.descendants(matching: .any)["accounts.row.00000000-0000-0000-0000-000000000201"]
        let bank = app.descendants(matching: .any)["accounts.row.00000000-0000-0000-0000-000000000202"]
        let wallet = app.descendants(matching: .any)["accounts.row.00000000-0000-0000-0000-000000000203"]
        XCTAssertTrue(UIWait.exists(cash))

        let search = app.textFields["accounts.list.searchField"]
        XCTAssertTrue(UIWait.exists(search))
        search.tap()
        search.typeText("wal")

        XCTAssertTrue(UIWait.exists(wallet))
        XCTAssertTrue(cash.waitForNonExistence(timeout: UIWait.timeout))
        XCTAssertFalse(bank.exists)

        search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 3))
        XCTAssertTrue(UIWait.exists(cash))
        XCTAssertTrue(UIWait.exists(bank))
        XCTAssertTrue(UIWait.exists(wallet))
    }

    @MainActor
    func test_ACC_007_delete_while_filtered_removes_the_swiped_account() {
        let app = TestAppLauncher.launch(fixture: .empty,
                                         ownedProducts: ["com.argimoney.module.accounts"])
        defer { app.terminate() }
        app.tabBars.buttons["More"].tap()
        app.buttons["Accounts"].tap()
        let cash = app.descendants(matching: .any)["accounts.row.00000000-0000-0000-0000-000000000201"]
        let bank = app.descendants(matching: .any)["accounts.row.00000000-0000-0000-0000-000000000202"]
        let wallet = app.descendants(matching: .any)["accounts.row.00000000-0000-0000-0000-000000000203"]
        XCTAssertTrue(UIWait.exists(cash))

        // Wallet is last in the full list but first in the filtered one.
        let search = app.textFields["accounts.list.searchField"]
        search.tap()
        search.typeText("Wallet")
        XCTAssertTrue(UIWait.exists(wallet))
        wallet.swipeLeft()
        let delete = app.buttons["Delete"].firstMatch
        XCTAssertTrue(UIWait.exists(delete))
        delete.tap()
        XCTAssertTrue(wallet.waitForNonExistence(timeout: UIWait.timeout))

        search.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 6))
        XCTAssertTrue(UIWait.exists(cash))
        XCTAssertTrue(UIWait.exists(bank))
        XCTAssertFalse(wallet.exists)
    }
}
