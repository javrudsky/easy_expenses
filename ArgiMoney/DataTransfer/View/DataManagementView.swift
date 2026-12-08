//
//  ImportExportView.swift
//  ArgiMoney
//
//  Created by Javier Avrudsky on 20/10/2026.
//
import SwiftUI

struct DataManagementView: View {
    let af: AppFactory
    let ds: DataStore
    @Environment(FeatureAccessManager.self) private var access
    @Environment(\.theme) private var theme

    init(factory: AppFactory,
         dataStore: DataStore) {
        af = factory
        ds = dataStore
    }
    
    var body: some View {
//        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppLayout.sectionSpacing) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Import & Export")
                            .font(.largeTitle.bold())

                        Text("Create a backup of your data or import transactions from a CSV file.")
                            .font(.subheadline)
                            .foregroundStyle(theme.textSecondary)
                    }
                    .padding(.bottom, 12)

                    NavigationLink {
                        try? createExportTransactionsView()
                    } label: {
                        DataFeatureCard(
                            title: "Export",
                            subtitle: "Create a CSV file with your transactions to save or share.",
                            icon: "square.and.arrow.up",
                            color: theme.brandPrimary
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("dataTransfer.exportButton")

                    NavigationLink {
                        try? createImportTransactionsView()
                    } label: {
                        DataFeatureCard(
                            title: "Import",
                            subtitle: "Add transactions from a CSV file to your account.",
                            icon: "square.and.arrow.down",
                            color: theme.accentPositive
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("dataTransfer.importButton")

                    NavigationLink {
                        genericImportDestination
                    } label: {
                        DataFeatureCard(
                            title: "Import Generic Format",
                            subtitle: "Add transactions from a CSV with date, category, account, detail and amount columns.",
                            icon: "tablecells",
                            color: theme.accentPositive
                        )
                    }
                    .buttonStyle(.plain)

                    DataInfoBox(
                        icon: "checkmark.shield",
                        title: "Your data stays on your device",
                        message: "Import and export files are created and processed locally. We never send your financial data to our servers."
                    )
                    .padding(.top, 12)
                }
                .padding(AppLayout.screenPadding)
            }
            .background(theme.screenBackground.ignoresSafeArea())
            .navigationTitle("Data")
            .navigationBarTitleDisplayMode(.inline)
//        }
    }
    
    @ViewBuilder
    private var genericImportDestination: some View {
        if access.isUnlocked(.advancedImport) {
            try? createGenericImportTransactionsView()
        } else {
            PremiumFeaturePreview(feature: .advancedImport,
                                  title: "Advanced Import",
                                  summary: "Import transactions from a flexible CSV without IDs, including category and account details.") {
                DataFeatureCard(
                    title: "Import Generic Format",
                    subtitle: "date, category, account, detail, amount",
                    icon: "tablecells",
                    color: theme.accentPositive
                )
                .padding(.horizontal)
            }
        }
    }

    private var hasPremium: Bool {
        access.isUnlocked(.advancedImport)
    }

    private func createExportTransactionsView() throws -> ExportTransactionsView<DefaultExportTransactionsViewModel> {
        if let vm = af.exportTransactionsViewModel(dataStore: ds, hasPremium: hasPremium) as? DefaultExportTransactionsViewModel {
            return ExportTransactionsView<DefaultExportTransactionsViewModel>(viewModel: vm)
        }
        throw ViewError.couldNotCreateView
    }
    
    private func createImportTransactionsView() throws -> ImportTransactionsView<DefaultImportTransactionsViewModel> {
        if let vm = af.importTransactionsViewModel(dataStore: ds, hasPremium: hasPremium) as? DefaultImportTransactionsViewModel {
            return ImportTransactionsView<DefaultImportTransactionsViewModel>(viewModel: vm)
        }
        throw ViewError.couldNotCreateView
    }

    private func createGenericImportTransactionsView() throws -> ImportTransactionsView<DefaultImportTransactionsViewModel> {
        if let vm = af.importGenericTransactionsViewModel(dataStore: ds, hasPremium: hasPremium) as? DefaultImportTransactionsViewModel {
            return ImportTransactionsView<DefaultImportTransactionsViewModel>(viewModel: vm)
        }
        throw ViewError.couldNotCreateView
    }

}
