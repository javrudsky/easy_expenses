//
//  AccountsViewCommunity.swift
//  ArgiMoney
//
//  Created by Javier Avrudsky on 09/11/2026.
//

import Foundation
import SwiftUI

struct AccountsViewWrapper: View {
    @Environment(\.theme) private var theme
    var body: some View {
        VStack {
            Text("Community view")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.screenBackground.ignoresSafeArea())
    }
}

struct IncomeCategoriesViewWrapper: View {
    @Environment(\.theme) private var theme
    var body: some View {
        VStack {
            Text("Community view")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.screenBackground.ignoresSafeArea())
    }
}

struct ExpenseCategoriesViewWrapper: View {
    @Environment(\.theme) private var theme
    var body: some View {
        VStack {
            Text("Community view")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.screenBackground.ignoresSafeArea())
    }
}

struct DefaultViewFactory: AppViewFactory {
    @MainActor
    func createAccountsView(dataStore: DataStore) -> AccountsViewWrapper {
        return AccountsViewWrapper()
    }
    
    @MainActor
    func createIncomeCategoriesView(dataStore: DataStore) -> IncomeCategoriesViewWrapper {
        return IncomeCategoriesViewWrapper()
    }
    
    @MainActor
    func createExpenseCategoriesView(dataStore: DataStore) -> ExpenseCategoriesViewWrapper {
        return ExpenseCategoriesViewWrapper()
    }


}
