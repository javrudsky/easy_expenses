import Foundation

enum AppClock {
    static var now: Date {
#if DEBUG
        if UITestLaunchConfiguration.isEnabled,
           let fixedNow = UITestLaunchConfiguration.fixedNow {
            return fixedNow
        }
#endif
        return .now
    }
}

enum AppPreferences {
    static var userDefaults: UserDefaults? {
#if DEBUG
        if UITestLaunchConfiguration.isEnabled {
            return UserDefaults(suiteName: UITestLaunchConfiguration.userDefaultsSuiteName)
        }
#endif
        return nil
    }
}

#if DEBUG

/// Test-only process configuration shared by the app bootstrap, reusable seed
/// data, parser and speech stub. Test persistence is isolated from real user data.
enum UITestLaunchConfiguration {
    static let arguments = ProcessInfo.processInfo.arguments

    static var isEnabled: Bool { arguments.contains("--ui-testing") }
    static var fixtureName: String { value(after: "--ui-test-fixture=") ?? "empty" }
    static var userDefaultsSuiteName: String { "com.argimoney.ui-tests" }
    static var transcript: String? { value(after: "--ui-test-transcript=") }
    static var parserDelaySeconds: Double { value(after: "--ui-test-parser-delay=").flatMap(Double.init) ?? 0 }

    static var ownedProducts: Set<PurchaseProduct> {
        guard let value = value(after: "--ui-test-products=") else { return [] }
        return Set(value.split(separator: ",").compactMap {
            PurchaseProduct(rawValue: String($0))
        })
    }

    static var fixedNow: Date? {
        guard let value = value(after: "--ui-test-now=") else { return nil }
        return ISO8601DateFormatter().date(from: value)
    }

    static func resetUserDefaults() {
        guard let defaults = UserDefaults(suiteName: userDefaultsSuiteName) else { return }
        defaults.removePersistentDomain(forName: userDefaultsSuiteName)
    }

    private static func value(after prefix: String) -> String? {
        arguments.first(where: { $0.hasPrefix(prefix) })
            .map { String($0.dropFirst(prefix.count)) }
    }
}

/// Reusable deterministic app data for UI and future integration tests.
/// Select `empty`, `november`, `many`, or `large` with `--ui-test-fixture=`.
enum UITestFixtureCatalog {
    static let food = Category(id: uuid("00000000-0000-0000-0000-000000000101"),
                               name: "Food", transactionType: .expense,
                               imageName: "fork.knife", rgbColor: "0.72, 0.27, 0.85, 1.0")
    static let transport = Category(id: uuid("00000000-0000-0000-0000-000000000102"),
                                    name: "Transport", transactionType: .expense,
                                    imageName: "car.fill", rgbColor: "1.0, 0.48, 0.12, 1.0")
    static let salary = Category(id: uuid("00000000-0000-0000-0000-000000000103"),
                                 name: "Salary", transactionType: .income,
                                 imageName: "dollarsign.circle.fill", rgbColor: "0.10, 0.64, 0.33, 1.0")
    static let freelance = Category(id: uuid("00000000-0000-0000-0000-000000000104"),
                                    name: "Freelance", transactionType: .income,
                                    imageName: "laptopcomputer", rgbColor: "0.10, 0.48, 0.96, 1.0")

    static let cash = Account(id: uuid("00000000-0000-0000-0000-000000000201"),
                              name: "Cash", imageName: "creditcard.fill",
                              rgbColor: "0.29, 0.52, 1.0, 1.0")
    static let bank = Account(id: uuid("00000000-0000-0000-0000-000000000202"),
                              name: "Bank", imageName: "building.columns.fill",
                              rgbColor: "0.10, 0.64, 0.33, 1.0")
    static let wallet = Account(id: uuid("00000000-0000-0000-0000-000000000203"),
                                name: "Wallet", imageName: "wallet.bifold.fill",
                                rgbColor: "0.60, 0.38, 0.88, 1.0")

    static let categories = [food, transport, salary, freelance]
    static let accounts = [cash, bank, wallet]
    static let expandedCategories = categories + (1...8).map { index in
        Category(id: uuid(String(format: "00000000-0000-0000-0000-%012d", 3_000 + index)),
                 name: "Extra expense \(index)", transactionType: .expense,
                 imageName: "tag.fill", rgbColor: "0.42, 0.51, 0.62, 1.0")
    }

    static let novemberTransactions: [Transaction] = [
        transaction("00000000-0000-0000-0000-000000001001", 2026, 11, 3,
                    category: salary, detail: "Monthly salary", type: .income,
                    account: bank, amount: 150_000),
        transaction("00000000-0000-0000-0000-000000001002", 2026, 11, 5,
                    category: food, detail: "Supermarket", type: .expense,
                    account: bank, amount: 25_000),
        transaction("00000000-0000-0000-0000-000000001003", 2026, 11, 7,
                    category: transport, detail: "Fuel", type: .expense,
                    account: cash, amount: 12_000),
        transaction("00000000-0000-0000-0000-000000001004", 2026, 11, 10,
                    category: food, detail: "Restaurant", type: .expense,
                    account: wallet, amount: 8_000),
        transaction("00000000-0000-0000-0000-000000001005", 2026, 11, 12,
                    category: freelance, detail: "Freelance work", type: .income,
                    account: bank, amount: 40_000),
        transaction("00000000-0000-0000-0000-000000001006", 2026, 10, 15,
                    category: food, detail: "Groceries", type: .expense,
                    account: cash, amount: 15_000)
    ]

    static func seed(into dataStore: DataStore, fixtureName: String) async {
        await dataStore.categoryRepo.insert(fixtureName == "many-categories" ? expandedCategories : categories)
        for account in accounts {
            try? await dataStore.accountRepo.insertOrUpdate(account)
        }

        let transactions: [Transaction]
        switch fixtureName {
        case "november":
            transactions = novemberTransactions
        case "many":
            transactions = novemberTransactions + (0..<50).map { index in
                transaction(String(format: "00000000-0000-0000-0000-%012d", 2_000 + index),
                            2026, 11, (index % 28) + 1,
                            category: index.isMultiple(of: 2) ? food : transport,
                            detail: "Fixture transaction \(index + 1)", type: .expense,
                            account: index.isMultiple(of: 2) ? cash : bank,
                            amount: Decimal(100 + index))
            }
        case "large":
            transactions = [
                transaction("00000000-0000-0000-0000-000000001099", 2026, 11, 10,
                            category: food, detail: "Large balance", type: .expense,
                            account: bank, amount: Decimal(string: "987654321.99")!)
            ]
        default:
            transactions = []
        }

        for item in transactions {
            try? await dataStore.transactionRepo.insertOrUpdate(item)
        }
    }

    static func uuid(_ value: String) -> UUID { UUID(uuidString: value)! }

    private static func transaction(_ id: String,
                                   _ year: Int,
                                   _ month: Int,
                                   _ day: Int,
                                   category: Category,
                                   detail: String,
                                   type: TransactionType,
                                   account: Account,
                                   amount: Decimal) -> Transaction {
        let date = Calendar(identifier: .gregorian).date(from: DateComponents(year: year,
                                                                             month: month,
                                                                             day: day,
                                                                             hour: 12))!
        return Transaction(id: uuid(id), date: date.timeIntervalSince1970,
                           category: category, detail: detail,
                           transactionType: type, account: account, amount: amount)
    }
}

/// Predictable parser used only by UI-test app launches; it avoids invoking
/// Apple Foundation Models during automation.
struct UITestInputParser: InputParser {
    func buildTransactionFrom(text: String,
                              categories: [Category],
                              accounts: [Account],
                              defaults: TransactionDefaults) async throws -> Transaction {
        try await Task.sleep(for: .seconds(UITestLaunchConfiguration.parserDelaySeconds))
        let pattern = #"[-+]?\d+(?:[.,]\d+)?"#
        guard let match = text.range(of: pattern, options: .regularExpression),
              let amount = Decimal(string: text[match].replacingOccurrences(of: ",", with: ".")) else {
            throw ParserError.onParsing(String(localized: "No parsed text"))
        }

        let lowered = text.lowercased()
        let isIncome = ["income", "received", "earned", "salary"].contains {
            lowered.contains($0)
        }
        let type: TransactionType = isIncome ? .income : .expense
        let category = categories.first(where: { lowered.contains($0.name.lowercased()) })
            ?? (type == .income ? defaults.incomeCategory : defaults.expenseCategory)
        let account = accounts.first(where: { lowered.contains($0.name.lowercased()) }) ?? defaults.account

        return Transaction(id: UUID(), date: defaults.date, category: category,
                           detail: text, transactionType: type, account: account, amount: amount)
    }
}

/// Emits the configured transcript when the test ends a recording gesture.
actor UITestAudioTranscriber: AudioTranscriber {
    private var continuation: AsyncStream<AudioTranscriberResult>.Continuation?

    func start() async throws -> AsyncStream<AudioTranscriberResult>? {
        let (stream, continuation) = AsyncStream.makeStream(of: AudioTranscriberResult.self)
        self.continuation = continuation
        return stream
    }

    func stop() async {
        if let transcript = UITestLaunchConfiguration.transcript {
            continuation?.yield(AudioTranscriberResult(text: transcript, isFinal: true))
        }
        continuation?.finish()
        continuation = nil
    }
}
#endif
