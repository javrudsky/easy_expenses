//
//  SummaryCard.swift
//  ArgiMoney
//
//  Created by Javier Avrudsky on 07/10/2026.
//

import Foundation
import SwiftUI

struct SummaryCard: View {
    @Environment(\.theme) private var theme
    var totals: TransactionTotals
    var widthFraction: CGFloat = 1.0
    var heightFraction: CGFloat? = nil

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width * widthFraction
            let h = heightFraction.map { proxy.size.height * $0 }
            let base = min(proxy.size.width, proxy.size.height)
            let spacing = max(8, base * 0.02)
            let padding = max(12, base * 0.03)
            let headerFontSize: CGFloat = max(16, base * 0.045)
            let subtitleFontSize: CGFloat = max(12, base * 0.032)
            let valueFontSize: CGFloat = max(18, base * 0.06)
            let iconFontSize: CGFloat = max(12, base * 0.035)

            VStack(spacing: spacing) {
                // Header
                HStack {
                    Text("This month")
                        .font(.system(size: headerFontSize, weight: .semibold))
                    Spacer()
                    // Use a Menu if you want it actionable
                    Image(systemName: "chevron.down")
                        .font(.system(size: subtitleFontSize))
                        .foregroundStyle(theme.textSecondary)
                        .accessibilityHidden(true)
                }

                // Stats
                HStack(spacing: 0) {
                    StatColumn(
                        icon: "arrow.up.right.circle.fill",
                        iconColor: theme.accentPositive,
                        title: "Income",
                        value: totals.income,
                        valueColor: theme.textPrimary,
                        titleFontSize: subtitleFontSize,
                        valueFontSize: valueFontSize,
                        iconFontSize: iconFontSize
                    )
                    Divider().padding(.vertical, 6)
                    StatColumn(
                        icon: "arrow.down.right.circle.fill",
                        iconColor: theme.accentNegative,
                        title: "Expenses",
                        value: totals.expenses,
                        valueColor: theme.textPrimary,
                        titleFontSize: subtitleFontSize,
                        valueFontSize: valueFontSize,
                        iconFontSize: iconFontSize
                    )
                    Divider().padding(.vertical, 6)
                    StatColumn(
                        icon: "equal.circle.fill",
                        iconColor: totals.result >= 0 ? theme.accentPositive : theme.accentNegative,
                        title: "Result",
                        value: totals.result,
                        valueColor: totals.result >= 0 ? theme.accentPositive : theme.accentNegative,
                        titleFontSize: subtitleFontSize,
                        valueFontSize: valueFontSize,
                        iconFontSize: iconFontSize
                    )
                }
            }
            .padding(padding)
            .frame(width: w, height: h, alignment: .center)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(theme.separator, lineWidth: 0.5)
            )
            .shadow(color: theme.shadowColor, radius: 8, y: 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top) // position inside GeometryReader
        }
    }
}

private struct StatColumn: View {
    
    @Environment(\.theme) private var theme
    let icon: String
    let iconColor: Color
    let title: String
    let value: Decimal
    let valueColor: Color
    let titleFontSize: CGFloat
    let valueFontSize: CGFloat
    let iconFontSize: CGFloat

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: iconFontSize, weight: .semibold))
                    .foregroundStyle(iconColor)
                Text(LocalizedStringKey(title))
                    .font(.system(size: titleFontSize))
                    .foregroundStyle(theme.textSecondary)
            }
            Text(value, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                .font(.system(size: valueFontSize, weight: .semibold, design: .rounded))
                .foregroundStyle(valueColor)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.vertical, 4)
    }
}
