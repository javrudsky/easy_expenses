//
//  Factory.swift
//  EasyExpenses
//
//  Created by Javier Avrudsky on 11/09/2026.
//

import Foundation
import SwiftData
import AVFoundation

protocol AppFactory {
    
    static func createModelContainer(inMemory: Bool) throws -> ModelContainer
    func createTransactionRepository() -> TransactionRepository
    func createCategoryRepository() -> CategoryRepository
    func createAccountRepository() -> AccountRepository
    func createAudioTranscriber() -> AudioTranscriber
    func createInputParser() -> InputParser
    
    
    func dataStore() -> DataStore
    func appValues() -> AppValues
    
    // MARK: - Main actor declarations
    @MainActor func audioRecordingViewModel(dataStore: DataStore) -> any AudioRecordingViewModel
    @MainActor func transactionsViewModel(dataStore: DataStore) -> any TransactionsViewModel
    
    @MainActor func exportTransactionsViewModel(dataStore: DataStore, hasPremium: Bool) -> any ExportTransactionsViewModel
    @MainActor func importTransactionsViewModel(dataStore: DataStore, hasPremium: Bool) -> any ImportTransactionsViewModel
    @MainActor func importGenericTransactionsViewModel(dataStore: DataStore, hasPremium: Bool) -> any ImportTransactionsViewModel

    @MainActor func transactionFormService(dataStore: DataStore) -> TransactionFormViewService
    @MainActor func dataTransferService(dataStore: DataStore, hasPremium: Bool) -> DataTransferService
}

struct DefaultAppFactory: AppFactory {
    let modelContainer: ModelContainer
    private let valueStore: any ValueStore
    private let useUITestDoubles: Bool

    init(modelContainer: ModelContainer? = nil,
         inMemory: Bool = false,
         valueStore: any ValueStore = DefaultValueStore(),
         useUITestDoubles: Bool = false) throws {
        self.valueStore = valueStore
        self.useUITestDoubles = useUITestDoubles
        if let mc = modelContainer {
            self.modelContainer = mc
        } else {
            self.modelContainer = try Self.createModelContainer(inMemory: inMemory)
        }
    }
    
    // Visible for testing
    static func createModelContainer(inMemory: Bool) throws -> ModelContainer {
        let schema = Schema([
            TransactionModel.self,
            CategoryModel.self,
            AccountModel.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
   
    func createTransactionRepository() -> TransactionRepository {
        // Create a SwiftData-backed Database from the ModelContext
        return SwiftDataTransactionRepository(modelContainer: modelContainer,
                                              transactionMapper: DefaultTransactionMapper())
    }
    
    func createCategoryRepository() -> CategoryRepository {
        return SwiftDataCategoryRepository(modelContainer: modelContainer)
    }
    
    func createAccountRepository() -> AccountRepository {
        return SwiftDataAccountRepository(modelContainer: modelContainer)
    }
    
    func dataStore() -> DataStore {
        DataStore(
            transactionRepo: createTransactionRepository(),
            categoryRepo: createCategoryRepository(),
            accountRepo: createAccountRepository()
        )
    }
        
    func createAudioTranscriber() -> AudioTranscriber {
#if DEBUG
        if useUITestDoubles { return UITestAudioTranscriber() }
#endif
        return DictationSpeechTranscriber()
    }

    func createInputParser() -> InputParser {
#if DEBUG
        if useUITestDoubles { return UITestInputParser() }
#endif
        //return DummyInputParser()
        return LLMParser()
    }
    
    func appValues() -> AppValues {
        return DefaultAppValues(valueStore: valueStore)
    }
    
    // MARK: - Main Actor definitions
    @MainActor
    func transactionsViewModel(dataStore: DataStore) -> any TransactionsViewModel {
        return DefaultTransactionsViewModel(formService: DefaultTransactionFormViewService(dataStore: dataStore),
                                            dataStore: dataStore)
    }
    
    @MainActor func audioRecordingViewModel(dataStore: DataStore) -> any AudioRecordingViewModel {
        return DefaultAudioRecordingViewModel(analyzer: createAudioTranscriber(),
                                              inputParser: createInputParser(),
                                              formService: DefaultTransactionFormViewService(dataStore: dataStore),
                                              dataStore: dataStore,
                                              appValues: appValues())
    }
    
    @MainActor
    func exportTransactionsViewModel(dataStore: DataStore, hasPremium: Bool) -> any ExportTransactionsViewModel {
        let ts = dataTransferService(dataStore: dataStore, hasPremium: hasPremium)
        return DefaultExportTransactionsViewModel(dataTransferService: ts)
    }

    @MainActor
    func importTransactionsViewModel(dataStore: DataStore, hasPremium: Bool) -> any ImportTransactionsViewModel {
        let ts = dataTransferService(dataStore: dataStore, hasPremium: hasPremium)
        return DefaultImportTransactionsViewModel(dataTransferService: ts)
    }

    @MainActor
    func importGenericTransactionsViewModel(dataStore: DataStore, hasPremium: Bool) -> any ImportTransactionsViewModel {
        let ts = dataTransferService(dataStore: dataStore, hasPremium: hasPremium)
        return DefaultImportTransactionsViewModel(dataTransferService: ts, format: .generic)
    }

    @MainActor
    func transactionFormService(dataStore: DataStore) -> TransactionFormViewService {
        return DefaultTransactionFormViewService(dataStore: dataStore)
    }
    
    @MainActor
    func dataTransferService(dataStore: DataStore, hasPremium: Bool) -> DataTransferService {
        return DefaultDataTransferService(dataStore: dataStore, hasPremium: hasPremium)
    }
}
