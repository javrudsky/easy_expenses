//
//  ImportTransactionsView.swift
//  ArgiMoney
//
//  Created by Javier Avrudsky on 20/10/2026.
//

import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct ImportTransactionsView<VM: ImportTransactionsViewModel>: View {
    @ObservedObject private var viewModel: VM
    @Environment(\.theme) private var theme
    @State private var showingFileImporter = false
    @State private var showingError = false
    @State private var isShowingPreview = false
    @State private var showSuccess = false

    init(viewModel: VM) {
        self.viewModel = viewModel
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppLayout.sectionSpacing) {
                HStack(spacing: 18) {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 34))
                        .foregroundStyle(theme.accentPositive)
                        .frame(width: 88, height: 88)
                        .background(theme.accentPositive.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 22))

                    VStack(alignment: .leading, spacing: 8) {
                        Text(viewModel.format.headerTitle)
                            .font(.title3.bold())

                        Text(viewModel.format.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(theme.textSecondary)
                    }
                }

                VStack(spacing: AppLayout.listRowSpacing) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 42))
                        .foregroundStyle(theme.accentPositive)

                    Text(viewModel.selectedFile?.lastPathComponent ?? String(localized: "Select a CSV file"))
                        .font(.headline)
                        .lineLimit(2)

                    Text(viewModel.format.fileHint)
                        .font(.subheadline)
                        .foregroundStyle(theme.textSecondary)
                        .multilineTextAlignment(.center)

                    Button {
                        showingFileImporter = true
                    } label: {
                        Label("Choose File", systemImage: "folder")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(theme.onBrandPrimary)
                    .background(theme.accentPositive)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.top, 8)
                    .accessibilityIdentifier("dataTransfer.chooseImportFile")
                }
                .frame(maxWidth: .infinity)
                .padding(AppLayout.cardPadding)
                .background(theme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 22))

                if viewModel.selectedFile != nil {
                    Button {
                        Task {
                            do {
                                let _ = try await viewModel.importCsv()
                                isShowingPreview = true
                                // TODO: Navigate to preview using the returned summary
                            } catch {
                                showingError = true
                            }
                        }
                    } label: {
                        Text("Continue to Preview")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(theme.onBrandPrimary)
                    .background(theme.brandPrimary)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .disabled(viewModel.isImporting)
                }

                DataInfoBox(
                    icon: "info.circle",
                    title: "Before importing",
                    message: "Review your transactions before adding them. Argi will check the file for errors and possible duplicates."
                )
            }
            .padding(AppLayout.screenPadding)
        }
        .navigationDestination(isPresented: $isShowingPreview) {
            ImportPreviewView(viewModel: viewModel,
                              onCancel: { isShowingPreview = false },
                              onProceed: {
                Task {
                    do {
                        try await viewModel.proceedImport()
                        showSuccess = true
                    } catch {
                        showingError = true
                    }
                    isShowingPreview = false
                }
            })
        }
        .background(theme.screenBackground.ignoresSafeArea())
        .navigationTitle(viewModel.format.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .fileImporter(
            isPresented: $showingFileImporter,
            allowedContentTypes: [.commaSeparatedText]
        ) { result in
            switch result {
            case .success(let url):
                viewModel.setSelectedFile(url)
            case .failure(let error):
                viewModel.lastError = error.localizedDescription
                showingError = true
            }
        }
        .alert("Unable to Open File", isPresented: $showingError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.lastError ?? String(localized: "An unknown error occurred."))
        }
        .confirmationDialog("Import Success", isPresented: $showSuccess) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Transactions imported")
        }
    }
}
