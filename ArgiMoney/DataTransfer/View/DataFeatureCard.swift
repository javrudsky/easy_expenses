//
//  DataFeatureCard.swift
//  ArgiMoney
//
//  Created by Javier Avrudsky on 20/10/2026.
//

import SwiftUI

struct DataFeatureCard: View {
    @Environment(\.theme) private var theme
    let title: String
    let subtitle: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(color)
                .frame(width: 80, height: 80)
                .background(theme.subtleBrandBackground)
                .clipShape(RoundedRectangle(cornerRadius: 22))

            VStack(alignment: .leading, spacing: 6) {
                Text(LocalizedStringKey(title))
                    .font(.headline)
                    .foregroundStyle(theme.textPrimary)

                Text(LocalizedStringKey(subtitle))
                    .font(.subheadline)
                    .foregroundStyle(theme.textSecondary)
            }

            Spacer(minLength: 4)

            Image(systemName: "chevron.right")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.textSecondary.opacity(0.7))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

struct DataInfoBox: View {
    @Environment(\.theme) private var theme
    let icon: String
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(theme.brandPrimary)

            VStack(alignment: .leading, spacing: 6) {
                Text(LocalizedStringKey(title))
                    .font(.subheadline.weight(.semibold))

                Text(LocalizedStringKey(message))
                    .font(.subheadline)
                    .foregroundStyle(theme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(theme.faintBrandBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
