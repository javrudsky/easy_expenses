//
//  SettingsView.swift
//  ArgiMoney
//
//  Created by Javier Avrudsky on 04/11/2026.
//

import Foundation
import SwiftUI

struct SettingsView: View {
    @Environment(\.theme) private var theme
    @AppStorage("transactionGrouping", store: AppPreferences.userDefaults)
    private var transactionGrouping: TransactionGrouping = .day
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Transactions") {
                    Picker("Group transactions", selection: $transactionGrouping) {
                        ForEach(TransactionGrouping.allCases) { grouping in
                            Text(grouping.title).tag(grouping)
                        }
                    }
                    .accessibilityIdentifier("settings.transactionGrouping")
                }
                Section("Premium") {
                    NavigationLink {
                        PremiumStoreView()
                    } label: {
                        Label("Premium & Purchases", systemImage: "crown.fill")
                    }
                }
            }
            .listRowSpacing(AppLayout.listRowSpacing)
            .listRowBackground(theme.listRowBackground)
            .scrollContentBackground(.hidden)
            .background(theme.screenBackground.ignoresSafeArea())
            .navigationTitle("Settings")
        }
    }
}
