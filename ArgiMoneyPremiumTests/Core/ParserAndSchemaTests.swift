import Foundation
import Testing
@testable import ArgiMoneyPremium

@Suite("Parser and schema tests")
struct ParserAndSchemaTests {
    private let expenseCategory = Category(name: "food", transactionType: .expense, imageName: "fork.knife", rgbColor: "#FF0000")
    private let incomeCategory = Category(name: "salary", transactionType: .income, imageName: "dollarsign.circle.fill", rgbColor: "#00FF00")
    private let account = Account(name: "Cash", imageName: "creditcard.fill", rgbColor: "0.29, 0.52, 1.0, 1.0")

    private var defaults: TransactionDefaults {
        TransactionDefaults(
            date: 42,
            incomeCategory: incomeCategory,
            expenseCategory: expenseCategory,
            account: account
        )
    }

    @Test
    func dummyParserBuildsExpenseUsingMatchingCategory() async throws {
        let transaction = try await DummyInputParser().buildTransactionFrom(
            text: "expense 12.50 food lunch",
            categories: [expenseCategory, incomeCategory],
            accounts: [account],
            defaults: defaults
        )

        #expect(transaction.transactionType == .expense)
        #expect(transaction.amount == 12.50)
        #expect(transaction.category == expenseCategory)
        #expect(transaction.account == account)
        #expect(transaction.date == 42)
        #expect(transaction.detail == "lunch")
    }

    @Test
    func dummyParserBuildsIncomeAndUsesDefaultWhenNoCategoryIsRecognized() async throws {
        let transaction = try await DummyInputParser().buildTransactionFrom(
            text: "income 1000 sidegig",
            categories: [expenseCategory, incomeCategory],
            accounts: [account],
            defaults: defaults
        )

        #expect(transaction.transactionType == .income)
        #expect(transaction.amount == 1000)
        #expect(transaction.category == incomeCategory)
        #expect(transaction.detail == "sidegig")
    }

    @Test
    func dummyParserRejectsMissingOrAmbiguousTransactionType() async {
        await #expect(throws: ParserError.self) {
            _ = try await DummyInputParser().buildTransactionFrom(
                text: "12.50 food lunch",
                categories: [expenseCategory],
                accounts: [account],
                defaults: defaults
            )
        }
        await #expect(throws: ParserError.self) {
            _ = try await DummyInputParser().buildTransactionFrom(
                text: "expense income 12.50 food lunch",
                categories: [expenseCategory, incomeCategory],
                accounts: [account],
                defaults: defaults
            )
        }
    }

    @Test
    func generatedTransactionDecodesOptionalFields() throws {
        let generated = try JSONDecoder().decode(
            GeneratedTransaction.self,
            from: Data("{\"transactionType\":\"income\",\"amount\":10.5}".utf8)
        )

        #expect(generated.transactionType == "income")
        #expect(generated.amount == 10.5)
        #expect(generated.category == nil)
        #expect(generated.detail == nil)
        #expect(generated.account == nil)
    }
}

@Suite("LLM parser account selection tests")
struct LLMParserAccountTests {
    private let cash = Account(name: "Cash", imageName: "creditcard.fill", rgbColor: "0.29, 0.52, 1.0, 1.0")
    private let bank = Account(name: "Bank", imageName: "building.columns.fill", rgbColor: "0.10, 0.64, 0.33, 1.0")

    private func defaults(account: Account) -> TransactionDefaults {
        let category = ArgiMoneyPremium.Category(name: "Food", transactionType: .expense,
                                                 imageName: "fork.knife", rgbColor: "#FF0000")
        return TransactionDefaults(date: 0, incomeCategory: category, expenseCategory: category, account: account)
    }

    @Test
    func usesTheAccountTheModelChose() {
        #expect(LLMParser.account(named: "Bank", in: [cash, bank], defaultValue: cash) == bank)
    }

    @Test(arguments: [nil, "Unknown"] as [String?])
    func fallsBackToTheDefaultAccount(name: String?) {
        #expect(LLMParser.account(named: name, in: [cash, bank], defaultValue: cash) == cash)
    }

    @Test
    func tellsTheModelTheDefaultAccount() {
        #expect(LLMParser.defaultAccountName(accounts: [bank, cash], defaults: defaults(account: cash)) == "Cash")
    }

    @Test
    func usesTheFirstAccountWhenTheDefaultIsNotInTheList() {
        let removed = Account(name: "Old", imageName: "creditcard.fill", rgbColor: "0.29, 0.52, 1.0, 1.0")

        #expect(LLMParser.defaultAccountName(accounts: [bank, cash], defaults: defaults(account: removed)) == "Bank")
        #expect(LLMParser.defaultAccountName(accounts: [], defaults: defaults(account: removed)) == nil)
    }
}
