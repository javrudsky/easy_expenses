import Foundation
import SwiftUI
import Charts

struct ReportCard<Content: View>: View {
    @Environment(\.theme) private var theme
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: AppLayout.listRowSpacing) { content }
            .padding(AppLayout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.cardBackground, in: RoundedRectangle(cornerRadius: 17))
            .shadow(color: theme.shadowColor, radius: 10, y: 4)
    }
}

struct ReportPeriodPicker: View {
    @Binding var selection: ReportDateSelection
    @Environment(\.theme) private var theme
    var body: some View {
        VStack(spacing: AppLayout.listRowSpacing) {
            HStack(spacing: 3) {
                ForEach(ReportPeriod.allCases) { period in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { selection.period = period }
                    } label: {
                        Text(period.localizedTitle)
                            .font(.system(size: 12, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .foregroundStyle(selection.period == period ? theme.onBrandPrimary : theme.textPrimary)
                            .background(selection.period == period ? theme.brandPrimary : .clear, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("reports.period.\(period)")
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("reports.periodSelector")
            .padding(4)
            .background(theme.cardBackground, in: Capsule())
            if selection.period == .custom {
                VStack(spacing: 8) {
                    DatePicker("From", selection: $selection.from, displayedComponents: .date)
            DatePicker("To", selection: $selection.to, in: selection.from..., displayedComponents: .date)
                }
                .font(.subheadline)
                .padding(12)
                .background(theme.cardBackground, in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }
}

struct ReportMetric: View {
    @Environment(\.theme) private var theme
    let title: String
    let identifier: String
    let amount: Decimal
    let symbol: String
    let tint: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol).foregroundStyle(tint).font(.title3)
            Text(LocalizedStringKey(title)).font(.caption2).foregroundStyle(theme.textSecondary)
            Text(amount.reportCurrency)
                .font(.system(size: 14, weight: .bold))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .accessibilityIdentifier("reports.metric.\(identifier).amount")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(theme.cardBackground, in: RoundedRectangle(cornerRadius: 14))
    }
}

struct ReportMetricStrip: View {
    @Environment(\.theme) private var theme
    let income: Decimal
    let expenses: Decimal
    let balance: Decimal
    var body: some View {
        HStack(spacing: 7) {
            ReportMetric(title: String(localized: "Income"), identifier: "income",
                         amount: income, symbol: "arrow.up.right", tint: theme.accentPositive)
            ReportMetric(title: String(localized: "Expenses"), identifier: "expenses",
                         amount: expenses, symbol: "arrow.down.right", tint: theme.accentNegative)
            ReportMetric(title: String(localized: "Net Flow"), identifier: "net",
                         amount: balance, symbol: "equal", tint: theme.brandPrimary)
        }
    }
}

struct ReportItemRow<Item: ReportDisplayItem>: View {
    @Environment(\.theme) private var theme
    let item: Item
    let amount: Decimal
    var detail: String? = nil
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.imageName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(item.color)
                .frame(width: 38, height: 38)
                .background(item.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name).font(.subheadline.weight(.semibold))
                if let detail { Text(detail).font(.caption).foregroundStyle(theme.textSecondary) }
            }
            Spacer(minLength: 4)
            Text(amount.reportCurrency).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
        }
    }
}

struct ReportProgressRow: View {
    @Environment(\.theme) private var theme
    let item: Category
    let spent: Decimal
    let budget: Decimal
    var body: some View {
        VStack(spacing: 8) {
            ReportItemRow(item: item, amount: spent, detail: String(localized: "Budget: \(budget.reportCurrency)"))
            ProgressView(value: max(0, spent.reportDouble), total: max(1, budget.reportDouble))
                .tint(spent > budget ? theme.accentNegative : theme.brandPrimary)
        }
    }
}
