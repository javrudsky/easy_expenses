//
//  TransactionFormView.swift
//  EasyExpenses
//
//  Created by Javier Avrudsky on 10/09/2026.
//

import SwiftUI

enum TransactionFormResult {
    case created(date: Date, category: Category, detail: String,
                 type: TransactionType, account: Account, amount: Decimal)
    case updated(Transaction)
    case cancelled
}

enum CRUDOperation {
    case create
    case update
    case delete
}

struct TransactionFormConfig {
    var transaction: Transaction?
    var crudOperation: CRUDOperation
    var categories: [Category]
    var accounts: [Account]

    init(transaction: Transaction? = nil,
         crudOperation: CRUDOperation = .create,
         categories: [Category],
         accounts: [Account]) {
        self.transaction = transaction
        self.crudOperation = crudOperation
        self.categories = categories
        self.accounts = accounts
    }
}

struct TransactionFormView: View {
    var onComplete: (TransactionFormResult) -> Void
    private let cfg: TransactionFormConfig
    private let isPresented: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(FeatureAccessManager.self) private var access

    @State private var date: Date = AppClock.now
    @State private var inCategory: Category = AppDefaults.incomeCategory
    @State private var exCategory: Category = AppDefaults.expenseCategory
    @State private var detail = ""
    @State private var type: TransactionType = .expense
    @State private var account = Account(id: UUID(), name: "", imageName: "creditcard.fill",
                                        rgbColor: AppDefaults.defaultAccountColor)
    @State private var amountText = ""

    private enum Field: Hashable { case amount, detail }
    @FocusState private var focusedField: Field?

    init(config: TransactionFormConfig,
         isPresented: Bool = false,
         onComplete: @escaping (TransactionFormResult) -> Void) {
        self.cfg = config
        self.isPresented = isPresented
        self.onComplete = onComplete
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    detailsCard
                    categoryCard
                    descriptionCard
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
            }
            .background(theme.screenBackground.ignoresSafeArea())
            .navigationTitle(cfg.crudOperation == .create
                             ? String(localized: "New Transaction")
                             : String(localized: "Edit Transaction"))
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if isPresented {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { dismissAndSend(.cancelled) } label: {
                            Image(systemName: "xmark")
                        }
                        .accessibilityIdentifier("cancel-transaction")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: save) {
                        Image(systemName: "checkmark")
                            .font(.headline)
                    }
                    .disabled(!isValid)
                    .accessibilityIdentifier("save-transaction")
                }
            }
            .onAppear(perform: populateFromTransactionIfNeeded)
        }
    }

    private var detailsCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                fieldIcon("calendar")
                Text("Date")
                Spacer(minLength: 8)
                DatePicker("Date", selection: $date, displayedComponents: [.date])
                    .labelsHidden()
                    .fixedSize()
                    .accessibilityIdentifier("transaction-date")
            }
            .padding(.vertical, 12)

            cardDivider

            HStack(spacing: 12) {
                fieldIcon("arrow.up.arrow.down")
                TransactionTypeToggle(type: $type)
                    .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 12)

            cardDivider

            HStack(spacing: 12) {
                fieldIcon("dollarsign.circle")
                Text("Amount")
                Spacer(minLength: 8)
                TextField(String.currency(0), text: amountBinding)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .focused($focusedField, equals: .amount)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 9)
                    .frame(maxWidth: 170)
                            .background(theme.cardBackground)
                    .overlay {
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(theme.separator.opacity(0.45), lineWidth: 1)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .accessibilityIdentifier("transaction-amount")
                    .onChange(of: amountText) { _, newValue in
                        let filtered = filterInvalidCurrencyCharacters(newValue)
                        if amountText != filtered { amountText = filtered }
                    }
            }
            .padding(.vertical, 12)

            if showsAccountField {
                cardDivider
                accountRow
            }
        }
        .padding(.horizontal, 16)
        .cardSurface(background: theme.cardBackground)
    }

    private var accountRow: some View {
        HStack(spacing: 12) {
            fieldIcon("wallet.pass")
            Text("Account")
            Spacer(minLength: 8)
            if cfg.accounts.isEmpty {
                Text("No accounts")
                    .foregroundStyle(theme.textSecondary)
            } else {
                Menu {
                    ForEach(cfg.accounts, id: \.id) { option in
                        Button {
                            account = option
                        } label: {
                            if option.id == account.id {
                                Label(option.name, systemImage: "checkmark")
                            } else {
                                Text(option.name)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(account.name)
                            .lineLimit(1)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(theme.textPrimary)
                }
                .accessibilityIdentifier("transaction-account")
            }
        }
        .padding(.vertical, 12)
    }

    private var categoryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                fieldIcon("square.grid.2x2")
                Text("Category")
                    .font(.headline)
            }
            // Retain CategoryGridView's existing 3-column layout, selected
            // category styling, and More popover/list implementation.
            if type == .income {
                CategoryGridView(
                    items: cfg.categories.filter { $0.transactionType == .income },
                    value: $inCategory
                )
                .frame(maxWidth: .infinity)
            } else {
                CategoryGridView(
                    items: cfg.categories.filter { $0.transactionType == .expense },
                    value: $exCategory
                )
                .frame(maxWidth: .infinity)
            }
        }
        .padding(14)
        .cardSurface(background: theme.cardBackground)
    }

    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Description")
                .font(.headline)
            TextEditor(text: $detail)
                .frame(minHeight: 80)
                .scrollContentBackground(.hidden)
                .padding(6)
                .background(theme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .focused($focusedField, equals: .detail)
                .accessibilityIdentifier("transaction-detail")
        }
        .padding(16)
        .cardSurface(background: theme.cardBackground)
    }

    private var cardDivider: some View {
        Divider().padding(.leading, 44)
    }

    private func fieldIcon(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(theme.textPrimary)
            .frame(width: 32, height: 32)
            .background(theme.tertiaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: 9))
    }

    private func selectedCategory() -> Category {
        type == .income ? inCategory : exCategory
    }

    private var showsAccountField: Bool {
        access.isUnlocked(.accountCustomization)
    }

    /// Shows the plain number while editing, so the caret stays where the user puts it,
    /// and the currency format otherwise.
    private var amountBinding: Binding<String> {
        Binding(
            get: {
                guard focusedField != .amount, let amount = parsedAmount else { return amountText }
                return String.currency(amount)
            },
            set: { newValue in
                if focusedField == .amount { amountText = newValue }
            }
        )
    }

    private var parsedAmount: Decimal? {
        let decimalSeparator = Locale.current.decimalSeparator ?? "."
        let normalized = amountText.replacingOccurrences(of: decimalSeparator, with: ".")
        return Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX"))
    }

    private var isValid: Bool {
        guard let amount = parsedAmount, amount > 0 else { return false }
        return !showsAccountField || cfg.accounts.contains(where: { $0.id == account.id })
    }

    private func save() {
        guard let amount = parsedAmount, isValid else { return }
        if cfg.crudOperation == .update, var tx = cfg.transaction {
            tx.date = date.timeIntervalSince1970
            tx.category = selectedCategory()
            tx.detail = detail
            tx.transactionType = type
            tx.account = account
            tx.amount = amount
            dismissAndSend(.updated(tx))
        } else {
            dismissAndSend(.created(date: date,
                                    category: selectedCategory(),
                                    detail: detail,
                                    type: type,
                                    account: account,
                                    amount: amount))
        }
    }

    private func populateFromTransactionIfNeeded() {
        if let tx = cfg.transaction {
            date = Date(timeIntervalSince1970: tx.date)
            detail = tx.detail ?? ""
            type = tx.transactionType
            account = cfg.accounts.contains(where: { $0.id == tx.account.id })
                ? tx.account
                : cfg.accounts.first ?? tx.account
            let separator = Locale.current.decimalSeparator ?? "."
            amountText = NSDecimalNumber(decimal: tx.amount)
                .stringValue.replacingOccurrences(of: ".", with: separator)
            inCategory = populateCategory(cfg.categories, transactionType: .income, current: tx.category)
            exCategory = populateCategory(cfg.categories, transactionType: .expense, current: tx.category)
        } else {
            account = cfg.accounts.first ?? AppDefaults.account
            inCategory = populateCategory(cfg.categories, transactionType: .income,
                                          current: AppDefaults.incomeCategory)
            exCategory = populateCategory(cfg.categories, transactionType: .expense,
                                          current: AppDefaults.expenseCategory)
        }
    }

    private func populateCategory(_ categories: [Category],
                                  transactionType: TransactionType,
                                  current: Category) -> Category {
        let filtered = categories.filter { $0.transactionType == transactionType }
        return filtered.first(where: { $0.id == current.id }) ?? filtered.first ?? current
    }

    private func dismissAndSend(_ result: TransactionFormResult) {
        dismiss()
        onComplete(result)
    }

    private func filterInvalidCurrencyCharacters(_ input: String) -> String {
        let separator = Locale.current.decimalSeparator ?? "."
        let allowed = input.filter { $0.isNumber || String($0) == separator }
        let parts = allowed.components(separatedBy: separator)
        guard parts.count > 1 else { return allowed }
        return parts[0] + separator + String(parts[1].prefix(2))
    }
}

private extension View {
    func cardSurface(background: Color) -> some View {
        self
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

#Preview {
    TransactionFormView(
        config: TransactionFormConfig(
            categories: [AppDefaults.incomeCategory, AppDefaults.expenseCategory],
            accounts: []
        ),
        onComplete: { _ in }
    )
    .environment(FeatureAccessManager(service: MockPurchaseService()))
}
