
import Foundation
import SwiftUI
import SwiftData
import Combine

struct TransactionsView<VM: TransactionsViewModel>: View {
    
    @StateObject private var viewModel: VM
    
    @AppStorage("transactionGrouping", store: AppPreferences.userDefaults)
    private var grouping: TransactionGrouping = .day
    
    @Environment(\.theme) private var theme

    @State private var searchText = ""
    @State private var selectedFilter: TransactionFilter = .all
    
    @State private var showDeleteConfirmation = false
    @State private var pendingDeleteOffsets: IndexSet = []
    @State private var pendingDeleteTransaction: Transaction? = nil
    @State private var showingError = false
    @State private var errorMessage = ""
    
    @State private var showingMonthlySummary = true

    private let calendar = Calendar.current
    
    init(viewModel: VM) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    // MARK: - Data
    
    private var filteredTransactions: [Transaction] {
        viewModel.transactions
            .filter { tx in
                switch selectedFilter {
                case .all:
                    return true
                case .income:
                    return !tx.isExpense
                case .expenses:
                    return tx.isExpense
                }
            }
            .filter { tx in
                searchText.isEmpty ||
                tx.category.name.localizedCaseInsensitiveContains(searchText) ||
                (tx.detail ?? "")
                    .localizedCaseInsensitiveContains(searchText)
            }
            .sorted { $0.date > $1.date }
    }
    
    private var groupedTransactions: [TransactionGroup] {
        let grouped = Dictionary(grouping: filteredTransactions) { tx in
            let date = Date(timeIntervalSince1970: tx.date)
            
            switch grouping {
            case .day:
                return calendar.startOfDay(for: date)
            case .month:
                return calendar.dateInterval(
                    of: .month,
                    for: date
                )!.start
            }
        }
        
        return grouped.map { date, transactions in
            TransactionGroup(
                date: date,
                transactions: transactions.sorted {
                    $0.date > $1.date
                }
            )
        }
        .sorted { $0.date > $1.date }
    }
    
    private var totalBalance: Decimal {
        viewModel.transactions.reduce(Decimal.zero) { result, tx in
            result + (tx.isExpense ? -tx.amount : tx.amount)
        }
    }
    
    private var currentMonthTransactions: [Transaction] {
        viewModel.transactions.filter { tx in
            calendar.isDate(
                Date(timeIntervalSince1970: tx.date),
                equalTo: AppClock.now,
                toGranularity: .month
            )
        }
    }
    
    private var monthlyIncome: Decimal {
        currentMonthTransactions
            .filter { !$0.isExpense }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }
    
    private var monthlyExpenses: Decimal {
        currentMonthTransactions
            .filter(\.isExpense)
            .reduce(Decimal.zero) { $0 + $1.amount }
    }
    
    private var monthlyResult: Decimal {
        monthlyIncome - monthlyExpenses
    }
    
    // MARK: - Header
    private var headerView: some View {
        VStack(spacing: 8) {
            totalBalanceCard
            MonthlyBalanceView(
                inAudioRecording: false,
                incomeAmount: monthlyIncome,
                              expensesAmount: monthlyExpenses,
                              resultAmount: monthlyResult,
                              showingDetail: false,
                              accessibilityPrefix: "transactions")
            searchAndFilter
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(theme.screenBackground)
    }
    
    // MARK: - Body
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                headerView
                    .zIndex(1)
                
                transactionsList
            }
            .background(theme.screenBackground)
            .navigationTitle("Transactions")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        let config = TransactionFormConfig(
                            transaction: nil,
                            crudOperation: .create,
                            categories: viewModel.categories,
                            accounts: viewModel.accounts
                        )
                        TransactionFormView(config: config) {
                            handleResult(result: $0)
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add")
                    .accessibilityIdentifier("add-transaction")
                }
            }
            .confirmationDialog(
                "Delete selected transactions?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    deletePendingTransactions()
                }
                
                Button("Cancel", role: .cancel) {
                    pendingDeleteOffsets = []
                }
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
            .onAppear {
                reloadViewModel()
                reloadData()
            }
            .overlay(alignment: .topLeading) {
#if DEBUG
                if UITestLaunchConfiguration.isEnabled,
                   !viewModel.categories.isEmpty,
                   !viewModel.accounts.isEmpty {
                    Text("Test data ready")
                        .font(.system(size: 1))
                        .frame(width: 1, height: 1)
                        .opacity(0.01)
                        .allowsHitTesting(false)
                        .accessibilityIdentifier("transactions.dataReady")
                }
#endif
            }
        }
    }
    
    // MARK: - Total Balance
    
    private var collapsedMonthlyBalanceCard: some View {
        
        HStack {
            HStack(alignment: .center, spacing: 10) {
                Text(AppClock.now.formatted(.dateTime.month(.abbreviated).year()))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(theme.textSecondary)
                
                Spacer(minLength: 8)
                
                Text(currency(monthlyResult))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(
                        monthlyResult >= 0 ? theme.accentPositive : theme.accentNegative
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .contentTransition(.numericText())
                    .layoutPriority(1)
            }
        }
        .padding(.horizontal, 20)
    }
    
    private var totalBalanceCard: some View {
        HStack {
            HStack(alignment: .center, spacing: 10) {
                Text("Total Balance")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(theme.textSecondary)
                
                Spacer(minLength: 8)
                        
                Text(currency(totalBalance))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(
                        totalBalance >= 0 ? theme.accentPositive : theme.accentNegative
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .contentTransition(.numericText())
                    .layoutPriority(1)
                    .padding(.trailing, 10)

            }
        }
        .padding(.leading, 20)
        .padding(.vertical, 10)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("transactions.totalBalance")
        .background {
            RoundedRectangle(cornerRadius: 18)
                .fill(theme.charCardBackground)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(
                    theme.brandPrimary.opacity(0.4),
                    lineWidth: 1.0
                )
        }
    }
    
    // MARK: - Search & Filter
    
    private var searchAndFilter: some View {
        HStack(spacing: 10) {
            
            SearchBarView(placeholder: "Search transactions...",
                          text: $searchText,
                          accessibilityIdentifier: "transactions.searchField")

            Menu {
                Picker("Filter", selection: $selectedFilter) {
                    ForEach(TransactionFilter.allCases) { filter in
                        Text(filter.title).tag(filter)
                    }
                }
            } label: {
                Image(systemName: "line.3.horizontal.decrease")
                    .font(.body.weight(.medium))
                    .foregroundStyle(theme.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(theme.cardBackground, in: Circle())
            }
            .accessibilityLabel("Filter transactions")
            .accessibilityIdentifier("transactions.filterButton")
        }
    }
    
    // MARK: - Transactions
    
    private var transactionsList: some View {
        List {
            ForEach(groupedTransactions) { group in
                groupHeader(group)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 0, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                
                ForEach(group.transactions) { tx in
                    transactionRow(tx)
                        .navigationLinkIndicatorVisibility(.hidden)
                        .overlay(alignment: .bottom) {
                            VStack {
                                Divider()
                                    .padding(.leading, 56)
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteTransaction(tx)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(theme.cardBackground.padding(.horizontal, 16))
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 0)
        .contentMargins(.bottom, 20, for: .scrollContent)
        .accessibilityIdentifier("transactions.list")
    }
    
    private func groupHeader(_ group: TransactionGroup) -> some View {
        HStack {
            Text(group.date, format: grouping == .day
                 ? .dateTime.day().month(.wide).year()
                 : .dateTime.month(.wide).year())
//            .font(.caption)
            .font(.headline)
            .foregroundStyle(theme.textSecondary)
            
            Spacer()
            
            Text(currency(group.balance))
                .font(.default.weight(.regular))
                .foregroundStyle(
                    group.balance >= 0 ? theme.accentPositive : theme.accentNegative
                )
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            theme.faintBrandBackground,
            in: RoundedRectangle(cornerRadius: 18)
        )
        .padding(.bottom, 4)
    }
    
    private func transactionRow(_ tx: Transaction) -> some View {
        NavigationLink {
            let config = TransactionFormConfig(
                transaction: tx,
                crudOperation: .update,
                categories: viewModel.categories,
                accounts: viewModel.accounts
            )
            
            TransactionFormView(config: config) {
                handleResult(result: $0)
            }
        } label: {
            HStack(spacing: 12) {
                
                Image(systemName: tx.category.imageName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(theme.onBrandPrimary)
                    .frame(width: 36, height: 36)
                    .background(Color(rgbaCsv: tx.category.rgbColor),
                        in: Circle()
                    )
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(tx.category.name)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(theme.textPrimary)
                    
                    if let detail = tx.detail, !detail.isEmpty {
                        Text(detail)
                            .font(.caption)
                            .foregroundStyle(theme.textSecondary)
                            .lineLimit(1)
                    }
                    
                    if grouping == .month {
                        Text(Date(timeIntervalSince1970: tx.date),
                             format: .dateTime.month(.abbreviated).day())
                            .font(.caption)
                            .foregroundStyle(theme.textSecondary)
                    }
                }
                
                Spacer(minLength: 8)
                
                Text(currency(tx.amount))
                    .font(.subheadline)
                    .foregroundStyle(tx.isExpense ? theme.accentNegative : theme.accentPositive)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(theme.textSecondary.opacity(0.7))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("transactions.row.\(tx.id.uuidString)")
        .contextMenu {
            Button(role: .destructive) {
                deleteTransaction(tx)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
        
    // MARK: - Helpers
    
    private func currency(_ amount: Decimal) -> String {
        String.currency(amount)
    }
    
    private func deleteTransaction(_ tx: Transaction) {
        if let index = viewModel.transactions.firstIndex(where: { $0.id == tx.id }) {
            pendingDeleteOffsets = IndexSet(integer: index)
        }
        Task {
            do {
                try await viewModel.delete(at: pendingDeleteOffsets)
                pendingDeleteOffsets = []
            } catch {
                errorMessage = error.localizedDescription
                showingError = true
            }
        }
    }
    
    private func deletePendingTransactions() {
        Task {
            do {
                try await viewModel.delete(at: pendingDeleteOffsets)
                pendingDeleteOffsets = []
            } catch {
                errorMessage = error.localizedDescription
                showingError = true
            }
        }
    }
    
    private func reloadViewModel() {
        Task {
            do {
                try await viewModel.reload()
            } catch {
                errorMessage = error.localizedDescription
                showingError = true
            }
        }
    }
    
    private func reloadData() {
        Task {
            await viewModel.reloadCategories()
            await viewModel.reloadAccounts()
        }
    }
    
    private func handleResult(result: TransactionFormResult) {
        switch result {
            
        case .created(let date, let category, let detail,
                      let type, let account, let amount):
            
            let builder = TransactionBuilder()
                .setting(date: date.timeIntervalSince1970)
                .setting(category: category)
                .setting(account: account)
                .setting(amount: amount)
                .setting(detail: detail)
            
            Task {
                do {
                    switch type {
                    case .expense:
                        try await viewModel.addExpense(using: builder)
                    case .income:
                        try await viewModel.addIncome(using: builder)
                    }
                } catch {
                    errorMessage = error.localizedDescription
                    showingError = true
                }
            }
            
        case .updated(let tx):
            Task {
                do {
                    try await viewModel.update(tx)
                } catch {
                    errorMessage = error.localizedDescription
                    showingError = true
                }
            }
            
        case .cancelled:
            break
        }
    }
}

// MARK: - Supporting Types

private enum TransactionFilter: String, CaseIterable, Identifiable {
    case all
    case income
    case expenses
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .all: String(localized: "All transactions")
        case .income: String(localized: "Income")
        case .expenses: String(localized: "Expenses")
        }
    }
}

private struct TransactionGroup: Identifiable {
    let date: Date
    let transactions: [Transaction]
    
    var id: Date { date }
    
    var balance: Decimal {
        transactions.reduce(Decimal.zero) { result, tx in
            result + (tx.isExpense ? -tx.amount : tx.amount)
        }
    }
}

#Preview {
    let cf = try! DefaultAppFactory(inMemory: true)
    let vm = cf.transactionsViewModel(
        dataStore: cf.dataStore()
    ) as! DefaultTransactionsViewModel
    
    TransactionsView<DefaultTransactionsViewModel>(viewModel: vm)
}
