import Foundation
import Testing
@testable import ArgiMoneyPremium

@Suite("Account and category service tests")
struct AccountCategoryServiceTests {
    @MainActor
    @Test
    func accountsViewModelLoadsAddsSavesAndDeletes() async throws {
        let repository = FakeAccountRepository()
        let existing = Account(name: "Cash", imageName: "creditcard.fill", rgbColor: "0.29, 0.52, 1.0, 1.0")
        let existing1 = Account(name: "Cash1", imageName: "creditcard.fill", rgbColor: "0.29, 0.52, 1.0, 1.0")
        try await repository.insertOrUpdate(existing)
        let viewModel = DefaultAccountsViewModel(repo: repository)

        await viewModel.load()
        #expect(viewModel.accounts == [existing])

        try await viewModel.save(existing1)
        
        let created = viewModel.accounts.first { $0.id == existing1.id }
        #expect(viewModel.accounts.count == 2)
        #expect(created?.name ?? "" == "Cash1")

        let renamed = Account(id: created?.id ?? UUID(), name: "Savings", imageName: "creditcard.fill", rgbColor: "0.29, 0.52, 1.0, 1.0")
        try await viewModel.save(renamed)
        #expect(viewModel.accounts.contains(renamed))

        try await viewModel.delete(ids: [existing.id])
        #expect(viewModel.accounts.contains(renamed))
        #expect(!viewModel.accounts.contains(existing))
    }

    @MainActor
    @Test
    func categoriesViewModelFiltersByTypeAndPersistsChanges() async throws {
        let repository = FakeCategoryRepository()
        let expense = Category(name: "Food", transactionType: .expense, imageName: "fork.knife", rgbColor: "1.0, 0.0, 0.0, 1.0")
        let expense1 = Category(name: "Drink", transactionType: .expense, imageName: "fork.knife", rgbColor: "1.0, 1.0, 0.0, 1.0")
        let income = Category(name: "Salary", transactionType: .income, imageName: "dollarsign.circle.fill", rgbColor: "0.0, 1.0, 0.0, 1.0")
        try await repository.insertOrUpdate(expense)
        try await repository.insertOrUpdate(income)
        let viewModel = DefaultCategoriesViewModel(transactionType: .expense, repo: repository)

        await viewModel.load()
        #expect(viewModel.categories == [expense])

        try await viewModel.save(expense1)
        let created = viewModel.categories[1]
        #expect(created.transactionType == .expense)
        let renamed = Category(id: expense1.id, name: "Transport", transactionType: .expense, imageName: created.imageName, rgbColor: created.rgbColor)
        try await viewModel.save(renamed)
        #expect(viewModel.categories.contains(renamed))

        try await viewModel.delete(ids: [expense.id])
        #expect(viewModel.categories.contains(renamed))
        #expect(!viewModel.categories.contains(expense))
    }

    @MainActor
    @Test
    func categoriesViewModelDeletesOnlyTheGivenIds() async throws {
        let repository = FakeCategoryRepository()
        let food = Category(name: "Food", transactionType: .expense, imageName: "fork.knife", rgbColor: "1.0, 0.0, 0.0, 1.0")
        let drink = Category(name: "Drink", transactionType: .expense, imageName: "cup.and.saucer.fill", rgbColor: "1.0, 1.0, 0.0, 1.0")
        let transport = Category(name: "Transport", transactionType: .expense, imageName: "car.fill", rgbColor: "0.0, 0.0, 1.0, 1.0")
        await repository.insert([food, drink, transport])
        let viewModel = DefaultCategoriesViewModel(transactionType: .expense, repo: repository)
        await viewModel.load()

        try await viewModel.delete(ids: [food.id, transport.id])

        #expect(viewModel.categories == [drink])
    }

    @MainActor
    @Test
    func categoriesViewModelIgnoresUnknownIdsOnDelete() async throws {
        let repository = FakeCategoryRepository()
        let food = Category(name: "Food", transactionType: .expense, imageName: "fork.knife", rgbColor: "1.0, 0.0, 0.0, 1.0")
        let drink = Category(name: "Drink", transactionType: .expense, imageName: "cup.and.saucer.fill", rgbColor: "1.0, 1.0, 0.0, 1.0")
        await repository.insert([food, drink])
        let viewModel = DefaultCategoriesViewModel(transactionType: .expense, repo: repository)
        await viewModel.load()

        try await viewModel.delete(ids: [UUID()])

        #expect(Set(viewModel.categories.map(\.id)) == [food.id, drink.id])
    }

    @MainActor
    @Test
    func accountsViewModelDeletesOnlyTheGivenIds() async throws {
        let repository = FakeAccountRepository()
        let cash = Account(name: "Cash", imageName: "creditcard.fill", rgbColor: "0.29, 0.52, 1.0, 1.0")
        let bank = Account(name: "Bank", imageName: "building.columns.fill", rgbColor: "0.10, 0.64, 0.33, 1.0")
        let wallet = Account(name: "Wallet", imageName: "wallet.bifold.fill", rgbColor: "0.60, 0.38, 0.88, 1.0")
        for account in [cash, bank, wallet] {
            try await repository.insertOrUpdate(account)
        }
        let viewModel = DefaultAccountsViewModel(repo: repository)
        await viewModel.load()

        try await viewModel.delete(ids: [cash.id, wallet.id])

        #expect(viewModel.accounts == [bank])
    }

    @MainActor
    @Test
    func accountsViewModelIgnoresUnknownIdsOnDelete() async throws {
        let repository = FakeAccountRepository()
        let cash = Account(name: "Cash", imageName: "creditcard.fill", rgbColor: "0.29, 0.52, 1.0, 1.0")
        let bank = Account(name: "Bank", imageName: "building.columns.fill", rgbColor: "0.10, 0.64, 0.33, 1.0")
        for account in [cash, bank] {
            try await repository.insertOrUpdate(account)
        }
        let viewModel = DefaultAccountsViewModel(repo: repository)
        await viewModel.load()

        try await viewModel.delete(ids: [UUID()])

        #expect(Set(viewModel.accounts.map(\.id)) == [cash.id, bank.id])
    }

    @MainActor
    @Test
    func transactionFormServiceReturnsRepositoryData() async throws {
        let categoryRepo = FakeCategoryRepository()
        let accountRepo = FakeAccountRepository()
        let transactionRepo = FakeTransactionRepository()
        let category = Category(name: "Food", transactionType: .expense, imageName: "fork.knife", rgbColor: "#FF0000")
        let account = Account(name: "Cash", imageName: "creditcard.fill", rgbColor: "0.29, 0.52, 1.0, 1.0")
        try await categoryRepo.insertOrUpdate(category)
        try await accountRepo.insertOrUpdate(account)
        let service = DefaultTransactionFormViewService(dataStore: DataStore(
            transactionRepo: transactionRepo,
            categoryRepo: categoryRepo,
            accountRepo: accountRepo
        ))

        let categories = await service.getCategories()
        let accounts = await service.getAccounts()

        #expect(categories == [category])
        #expect(accounts == [account])
    }
}
