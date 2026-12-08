import Foundation

enum SymbolCatalog {
    static let accounts = [
        "creditcard.fill", "banknote.fill", "building.columns.fill", "wallet.bifold.fill",
        "dollarsign.circle.fill", "eurosign.circle.fill", "sterlingsign.circle.fill",
        "yensign.circle.fill", "chart.line.uptrend.xyaxis", "chart.pie.fill",
        "briefcase.fill", "house.fill", "cart.fill", "gift.fill", "person.fill",
        "person.2.fill", "globe", "airplane", "car.fill", "fuelpump.fill",
        "bag.fill", "tag.fill", "star.fill", "bolt.fill", "phone.fill", "wifi",
        "laptopcomputer", "desktopcomputer", "ellipsis.circle"
    ]

    static let expenseCategories = [
        "cart.fill", "house.fill", "bolt.fill", "car.fill", "cross.case.fill",
        "fork.knife", "bag.fill", "repeat.circle.fill", "book.fill", "airplane",
        "doc.text.fill", "fuelpump.fill", "gift.fill", "heart.fill", "stethoscope",
        "gamecontroller.fill", "music.note", "ticket.fill", "briefcase.fill",
        "laptopcomputer", "chart.line.uptrend.xyaxis", "creditcard.fill", "phone.fill",
        "wifi", "bus.fill", "tram.fill", "bicycle", "figure.walk", "cup.and.saucer.fill",
        "takeoutbag.and.cup.and.straw.fill", "pawprint.fill", "dog.fill", "cat.fill",
        "leaf.fill", "tree.fill", "sun.max.fill", "moon.fill", "cloud.fill",
        "snowflake", "drop.fill", "flame.fill", "ellipsis.circle"
    ]

    static let incomeCategories = [
        "dollarsign.circle.fill", "banknote.fill", "briefcase.fill", "laptopcomputer",
        "building.2.fill", "chart.line.uptrend.xyaxis", "chart.pie.fill", "gift.fill",
        "creditcard.fill", "house.fill", "person.fill", "person.2.fill", "repeat.circle.fill",
        "trophy.fill", "graduationcap.fill", "ellipsis.circle"
    ]

    static func categories(for type: TransactionType) -> [String] {
        type == .income ? incomeCategories : expenseCategories
    }
}
