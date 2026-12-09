//
//  SearchBarView.swift
//  ArgiMoney
//

import SwiftUI

/// Reusable search field with a magnifying glass icon, material background and rounded border.
struct SearchBarView: View {
    let placeholder: LocalizedStringKey
    @Binding var text: String
    var accessibilityIdentifier: String = "searchField"

    @Environment(\.theme) private var theme

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(theme.textSecondary)

            TextField(placeholder, text: $text)
                .font(.subheadline)
                .autocorrectionDisabled()
                .accessibilityIdentifier(accessibilityIdentifier)
        }
        .safeAreaPadding(.horizontal)
        .padding(.vertical)
        .background(.thinMaterial)
        .overlay {
            RoundedRectangle(cornerRadius: 18.0)
                .stroke(theme.separator, lineWidth: 1)
        }
    }
}

#Preview {
    SearchBarView(placeholder: "Search...", text: .constant(""))
        .padding()
}
