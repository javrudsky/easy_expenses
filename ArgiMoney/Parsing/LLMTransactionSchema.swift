//
//  LLMTransactionSchema.swift
//  EasyExpenses
//
//  Created by Javier Avrudsky on 19/09/2026.
//

import Foundation
import FoundationModels

struct LLMTransactionSchema {
    
    static func transactionSchema(categories: [String],
                           accounts: [String],
                           defaultAccount: String? = nil) -> DynamicGenerationSchema {
        
        var properties = [
                DynamicGenerationSchema.Property(
                    name: "category",
                    description: "The category that best describes the transaction. Return the value 'Other' if you can't find a correct value.",
                    schema: DynamicGenerationSchema(
                        name: "category",
                        anyOf: categories
                    )
                ),
                DynamicGenerationSchema.Property(
                    name: "detail",
                    description: "A short description of the purpose of the transaction, such as groceries, dinner, fuel, or a doctor's appointment.",
                    schema: DynamicGenerationSchema(type: String.self)
                ),
                
                DynamicGenerationSchema.Property(
                    name: "transactionType",
                    description: "The transaction type. Use 'expense' when money was spent or paid, and 'income' when money was received.",
                    schema: DynamicGenerationSchema(
                        name: "transactionType",
                        anyOf: ["expense", "income"]
                    )
                ),
                
                DynamicGenerationSchema.Property(
                    name: "amount",
                    description: "The monetary amount of the transaction as a numeric value, without currency symbols.",
                    schema: DynamicGenerationSchema(type: Decimal.self)
                )
        ]
        
        // A schema can't offer an empty list of choices.
        if !accounts.isEmpty {
            let fallback = defaultAccount.map { " If the text doesn't mention an account, use '\($0)'." } ?? ""
            properties.append(
                DynamicGenerationSchema.Property(
                    name: "account",
                    description: "The account or payment method mentioned in the text.\(fallback)",
                    schema: DynamicGenerationSchema(
                        name: "account",
                        anyOf: accounts
                    )
                )
            )
        }
        
        return DynamicGenerationSchema(
            name: "GeneratedTransaction",
            description: "Structured information extracted from a financial transaction",
            properties: properties
        )
    }
}

// MARK: - LLM Generable transaction

struct GeneratedTransaction: Sendable, Decodable {
    
    var category: String?
    var detail: String?
    var transactionType: String
    var account: String?
    var amount: Decimal
}
