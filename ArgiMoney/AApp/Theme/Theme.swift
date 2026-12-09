//
//  Theme.swift
//  ArgiMoney
//
//  Created by Javier Avrudsky on 08/10/2026.
//

import SwiftUI
import Foundation

enum ThemeName: String, CaseIterable, Identifiable {
    case `default`
    var id: String { rawValue }
}

struct Theme {
    private(set) var name: ThemeName = .default
    var brandPrimary: Color
    var brandSecondary: Color

    // MARK: - Backgrounds
    var backgroundPrimary: Color
    var backgroundSecondary: Color
    var summaryCardBackground: Color
    var screenBackground: Color
    var listBackground: Color
    var listRowBackground: Color
    var tertiaryBackground: Color

    // MARK: - Text
    var textPrimary: Color
    var textSecondary: Color
    var onBrandPrimary: Color

    // MARK: - Accents / Status
    var accentPositive: Color
    var accentNegative: Color
    var accentLightPositive: Color
    var accentLightNegative: Color
    var statusWarning: Color
    var statusCaution: Color
    var accentContrast: Color

    // MARK: - Components
    var micIdleBackground: Color
    var micRecordingBackground: Color
    var cardBackground: Color
    var charCardBackground: Color
    var separator: Color
    var neutralIcon: Color
    var suggestedCategoryColors: [String]
    
    // MARK: - Form
    var inputFieldBorder: Color

    init(name: ThemeName) {
        self.name = name
        // MARK: - Brand
        brandPrimary = Theme.color("BrandPrimary", .accentColor, name)
        brandSecondary = Theme.color("SecondaryPrimary", Color.blue, name)

        // MARK: - Backgrounds
        backgroundPrimary = Theme.color("BgPrimary", .systemBackground, name)
        backgroundSecondary = Theme.color("BgSecondary", .secondarySystemBackground, name)
        listBackground = Theme.color("ListBG", Color.white, name)
        summaryCardBackground = Theme.color("SummaryCardBG", .systemGroupedBackground, name)
        screenBackground = Theme.color("ScreenBG", .systemGroupedBackground, name)
        listRowBackground = Theme.color("ListRowBackground", .secondarySystemGroupedBackground, name)
        tertiaryBackground = Theme.color("TertiaryBackground", .tertiarySystemGroupedBackground, name)

        // MARK: - Text
        textPrimary = Theme.color("TextPrimary", .primary, name)
        textSecondary = Theme.color("TextSecondary", .secondary, name)
        onBrandPrimary = Theme.color("OnBrandPrimary", Color.white, name)

        // MARK: - Accents / Status
        accentPositive = Theme.color("AccentPositive", Color.green, name)
        accentNegative = Theme.color("AccentNegative", Color.red, name)
        
        accentLightPositive = Theme.color("AccentLightPositive", Color.green, name)
        accentLightNegative = Theme.color("AccentLightNegative", Color.red, name)
        statusWarning = Theme.color("StatusWarning", Color.orange, name)
        statusCaution = Theme.color("StatusCaution", Color.yellow, name)
        accentContrast = Theme.color("AccentContrast", Color.orange, name)

        micIdleBackground = Theme.color("MicIdleBg", .blue.opacity(0.15), name)
        micRecordingBackground = Theme.color("MicRecordingBg", .red.opacity(0.20), name)
        cardBackground = Theme.color("CardBg", .secondarySystemGroupedBackground, name)
        charCardBackground = Theme.color("CharCardBG", .secondarySystemGroupedBackground, name)
        separator = Theme.color("Separator", UIColor.separator, name)
        neutralIcon = Theme.color("NeutralIcon", Color.gray, name)
        suggestedCategoryColors = [
            "1.00, 0.42, 0.21, 1.0",
            "0.29, 0.56, 0.89, 1.0",
            "0.96, 0.65, 0.14, 1.0",
            "0.49, 0.83, 0.13, 1.0",
            "0.82, 0.01, 0.11, 1.0",
            "0.56, 0.07, 1.00, 1.0",
            "1.0, 0.0, 0.00, 1.0",
            "0.0, 1.0, 0.00, 1.0",
            "0.0, 0.0, 1.00, 1.0"
        ]
        
        inputFieldBorder = Theme.color("InputFieldBorder", Color.gray, name)
    }

    var subtleBrandBackground: Color { brandPrimary.opacity(0.10) }
    var faintBrandBackground: Color { brandPrimary.opacity(0.05) }
    var warningBackground: Color { statusWarning.opacity(0.08) }
    var cautionBackground: Color { statusCaution.opacity(0.08) }
    var shadowColor: Color { Color.black.opacity(0.08) }
    
    private static func color(_ colorName: String, _ fallback: UIColor, _ theme: ThemeName = ThemeName.default) -> Color {
        return color(colorName, Color(fallback), theme)
    }
    
    private static func color(_ colorName: String, _ fallback: Color, _ theme: ThemeName = ThemeName.default) -> Color {
        let prefix = theme.rawValue
        let fullName = "\(prefix)_\(colorName)"
        print("Trying \(fullName)")
        if UIColor(named: fullName) != nil {
            print(fullName)
            return Color(fullName)
        }
        return fallback
    }
}

enum AppLayout {
    static let screenPadding: CGFloat = 16
    static let sectionSpacing: CGFloat = 16
    static let listRowSpacing: CGFloat = 10
    static let listRowVerticalPadding: CGFloat = 8
    static let gridSpacing: CGFloat = 12
    static let cardPadding: CGFloat = 16
}
