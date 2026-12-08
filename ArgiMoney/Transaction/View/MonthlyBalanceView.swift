//
//  BalanceHeaderView.swift
//  ArgiMoney
//
//  Created by Javier Avrudsky on 16/11/2026.
//

import Foundation
import SwiftUI

struct MonthlyBalanceView: View {
    
    @Environment(\.theme) private var theme
    var inAudioRecordig = true
    var incomeAmount: Decimal
    var expensesAmount: Decimal
    var resultAmount: Decimal
    @State var showingDetail = false
    var accessibilityPrefix: String = "balance"
    
    
    var body: some View {
        VStack {
            HStack {
                collapsedMonthlyBalanceCard
            }
            .padding(.leading, 5)
            .padding(.trailing, 5)
            .padding(.top, 2)
            .frame(height: 40)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(theme.faintBrandBackground)
            )

            
            if showingDetail {
                HStack(spacing: 12) {
                    VStack(spacing: 0) {
                        
                        summaryItem(
                            title: String(localized: "Income"),
                            accessibilityIdentifier: "\(accessibilityPrefix).incomeTotal",
                            amount: incomeAmount,
                            symbol: "arrow.up",
                            color: theme.accentPositive
                        )
                        
                        Divider()
                        
                        summaryItem(
                            title: String(localized: "Expenses"),
                            accessibilityIdentifier: "\(accessibilityPrefix).expenseTotal",
                            amount: expensesAmount,
                            symbol: "arrow.down",
                            color: theme.accentNegative
                        )
                        
                    }
                }
            }
        }
        .frame(height: showingDetail ? 120 : 40)
        .padding(.bottom, showingDetail ? 10 : 0)
        // Animate the frame change
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: showingDetail)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(!showingDetail ? theme.screenBackground : theme.summaryCardBackground)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(theme.separator.opacity(0.8))
        }
    }
    
    private var collapsedMonthlyBalanceCard: some View {
        
        HStack {
            HStack(alignment: .center, spacing: 8) {
                Text(headerTitle)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(theme.textSecondary)

                Image(systemName: "chevron.down")
                    .rotationEffect(.degrees(showingDetail ? 0 : -90))
                    .animation(.easeInOut(duration: 0.2), value: showingDetail)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(theme.neutralIcon)
                    .frame(width: 10, height: 10)

                Spacer(minLength: 8)
                
                Text(String.currency(resultAmount))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(
                        resultAmount >= 0 ? theme.accentPositive : theme.accentNegative
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .contentTransition(.numericText())
                    .layoutPriority(1)
                    .padding(.trailing, 5)
                    .accessibilityIdentifier("\(accessibilityPrefix).resultTotal")
            }
        }
        .padding(.leading, 15)
        .contentShape(Rectangle())
        .onTapGesture {
            showingDetail.toggle()
        }
    }
    
    private func summaryItem(
        title: String,
        accessibilityIdentifier: String,
        amount: Decimal,
        symbol: String,
        color: Color
    ) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 30, height: 30)
                .background(
                    color.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 10)
                )
                        
            Text(title)
                .font(.subheadline)
                .foregroundStyle(theme.textSecondary)
            
            Spacer(minLength: 4)
            
            Text(String.currency(amount))
                .font(.system(
                    size: 15,
                ))
                .foregroundStyle(
                    title == "Result" ? color : theme.textPrimary
                )
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .contentTransition(.numericText())
                .layoutPriority(1)
                .accessibilityIdentifier(accessibilityIdentifier)
                .padding(.trailing, 5)
        }
        .padding(.leading, 10)
        .frame(minHeight: 35)
    }
    
    private var month: String {
        return AppClock.now.formatted(.dateTime.month(.abbreviated)).capitalized
    }
    
    private var year: String {
        return AppClock.now.formatted(.dateTime.year())
    }

    private var headerTitle: String {
        if inAudioRecordig {
            return String(localized: "This Month")
        }
        return "\(month) \(year)"
    }

}
