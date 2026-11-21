//
//  EasyExpensesApp.swift
//  EasyExpenses
//
//  Created by Javier Avrudsky on 10/09/2026.
//

import SwiftUI
import SwiftData

@main
struct ArgiMoneyApp: App {

    @StateObject private var themeManager = ThemeManager.shared
    private let factory: AppFactory?
    @State private var featureAccess: FeatureAccessManager

    init() {
#if DEBUG
        if let supportDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            print("📂 DATABASE FOLDER:", supportDir.path)
        }
#endif
#if DEBUG
        let isUITesting = UITestLaunchConfiguration.isEnabled
        if isUITesting {
            UITestLaunchConfiguration.resetUserDefaults()
            factory = try? DefaultAppFactory(
                inMemory: true,
                valueStore: DefaultValueStore(suiteName: UITestLaunchConfiguration.userDefaultsSuiteName),
                useUITestDoubles: true
            )
        } else {
            factory = try? DefaultAppFactory()
        }

        if isUITesting {
            let service = MockPurchaseService(owned: UITestLaunchConfiguration.ownedProducts,
                                              permitsPurchases: true)
            _featureAccess = State(initialValue: FeatureAccessManager(service: service))
        } else {
#if PREMIUM
            let service = StoreKitPurchaseService()
#else
            let service = MockPurchaseService()
#endif
            _featureAccess = State(initialValue: FeatureAccessManager(service: service))
        }
#else
        factory = try? DefaultAppFactory()
#if PREMIUM
        let service = StoreKitPurchaseService()
#else
        let service = MockPurchaseService()
#endif
        _featureAccess = State(initialValue: FeatureAccessManager(service: service))
#endif
    }
    
    var body: some Scene {
        WindowGroup {
            if let factory = self.factory {
                AppRootView(appFactory: factory)
                    .environment(\.theme, themeManager.currentTheme)
                    .environment(featureAccess)
                    .task {
                        await featureAccess.start()
                    }
            } else {
                // Fallback in case factory initialization fails
                SomethingHappenView()
            }
        }
    }
}
