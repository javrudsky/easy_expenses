import Foundation
import SwiftUI
import Combine

@MainActor
protocol AudioRecordingViewModel: ObservableObject {
    var isRecording: Bool { get }
    var showsHoldHint: Bool { get }
    var isAnalyzing: Bool { get }
    var latestText: String { get }
    var isFinal: Bool { get }
    var pendingTransaction: Transaction? { get }
    var showTransactionForm: Bool { get set }
    var categories: [Category] { get }
    var accounts: [Account] { get }
    var totals: TransactionTotals { get }

    func startRecording()
    func stopRecording()
    func cancelRecording()
    func insertTransaction(builder: TransactionBuilder) async throws
    func reloadCategories() async
    func reloadAccounts() async
    func reloadTotals() async
}

@MainActor
final class DefaultAudioRecordingViewModel: AudioRecordingViewModel {
    @Published private(set) var isError: Bool = false
    @Published private(set) var isRecording: Bool = false
    @Published private(set) var showsHoldHint: Bool = false
    @Published private(set) var isAnalyzing: Bool = false
    @Published private(set) var latestText: String = ""
    @Published private(set) var isFinal: Bool = false
    @Published private(set) var pendingTransaction: Transaction? = nil
    @Published var showTransactionForm: Bool = false
    
    @Published private(set) var categories: [Category] = []
    @Published private(set) var accounts: [Account] = []
    @Published private(set) var totals: TransactionTotals = TransactionTotals(income: 0.0, expenses: 0.0)

    private let transcriber: AudioTranscriber
    private let inputParser: InputParser
    private let transactionRepo: TransactionRepository
    private let formService: TransactionFormViewService
    private var task: Task<Void, Never>?
    private enum MicrophoneState { case idle, starting, running, stopping }
    private var microphoneState: MicrophoneState = .idle
    private var stopAfterStart = false
    private var startAfterStop = false
    private var sessionID = 0
    private var holdHintTask: Task<Void, Never>?
    private let appValues: AppValues

    init(analyzer: AudioTranscriber,
         inputParser: InputParser,
         formService: TransactionFormViewService,
         dataStore: DataStore,
         appValues: AppValues) {
        self.transcriber = analyzer
        self.inputParser = inputParser
        self.transactionRepo = dataStore.transactionRepo
        self.formService = formService
        self.appValues = appValues
        Task {
            await reloadCategories()
            await reloadAccounts()
        }
    }
    
    /// `isRecording` follows the user's finger. The microphone starts and stops more
    /// slowly, so a press during that time waits for it instead of being lost.
    func startRecording() {
        if isRecording { return }
        isRecording = true
        hideHoldHint()
        if microphoneState == .idle {
            beginSession()
        } else {
            startAfterStop = true
        }
    }

    func stopRecording() {
        isRecording = false
        releaseMicrophone()
    }

    func cancelRecording() {
        isRecording = false
        // Cancel first: stopping ends the stream, which would otherwise open the form.
        task?.cancel()
        task = nil
        latestText = ""
        isFinal = false
        pendingTransaction = nil
        showTransactionForm = false
        // Don't wait for the model: it may take a while to notice the cancellation.
        isAnalyzing = false
        releaseMicrophone()
    }

    private func releaseMicrophone() {
        if startAfterStop {
            startAfterStop = false
            return
        }
        switch microphoneState {
        case .starting: stopAfterStart = true
        case .running: endSession()
        case .idle, .stopping: break
        }
    }

    private func beginSession() {
        microphoneState = .starting
        stopAfterStart = false
        sessionID += 1
        let session = sessionID
        task = Task {
            do {
                guard let stream = try await transcriber.start() else {
                    microphoneBecameIdle()
                    return
                }
                microphoneState = .running
                // The button was released before the microphone was ready.
                if stopAfterStart || Task.isCancelled {
                    endSession()
                }
                var latestText = ""
                for await result in stream {
                    latestText = result.text
                    self.isFinal = result.isFinal
                }
                // The stream ended by itself, without the user releasing the button.
                if session == sessionID, microphoneState == .running {
                    isRecording = false
                    endSession()
                }
                try Task.checkCancellation()
                // result.isFinal could never be true
                if latestText == "" {
                    presentHoldHint()
                    return
                }
                let tx = try await analyze(text: latestText)
                try Task.checkCancellation()
                self.pendingTransaction = tx
                self.showTransactionForm = true
                self.isError = false
            } catch is CancellationError {
                if microphoneState == .starting { microphoneBecameIdle() }
            } catch {
                // The parser reports a cancelled model request as its own error type.
                if Task.isCancelled {
                    if microphoneState == .starting { microphoneBecameIdle() }
                    return
                }
                // Handle error (permissions, unavailable, etc.)
                self.latestText = "Error: \(error.localizedDescription)"
                print("An error analyzing audio has occurred \(error)")
                self.pendingTransaction = nil
                self.showTransactionForm = false
                self.isError = true
                if microphoneState == .starting { microphoneBecameIdle() }
            }
        }
    }

    private func analyze(text: String) async throws -> Transaction {
        isAnalyzing = true
        // Cancelling already cleared it, and a newer analysis may be running by now.
        defer { if !Task.isCancelled { isAnalyzing = false } }
        return try await inputParser.buildTransactionFrom(text: text,
                                                          categories: categories,
                                                          accounts: accounts,
                                                          defaults: appValues.transactionDefaults())
    }

    private func endSession() {
        microphoneState = .stopping
        Task {
            await transcriber.stop()
            microphoneBecameIdle()
        }
    }

    private func microphoneBecameIdle() {
        microphoneState = .idle
        if startAfterStop {
            startAfterStop = false
            beginSession()
        } else {
            isRecording = false
        }
    }

    /// Nothing was heard, most often because the button was tapped instead of held.
    private func presentHoldHint() {
        if isRecording { return }
        showsHoldHint = true
        holdHintTask = Task {
            try? await Task.sleep(for: .seconds(3))
            if !Task.isCancelled { showsHoldHint = false }
        }
    }

    private func hideHoldHint() {
        holdHintTask?.cancel()
        holdHintTask = nil
        showsHoldHint = false
    }
    
    func insertTransaction(builder: TransactionBuilder) async throws {
        try await transactionRepo.insertOrUpdate(builder.build())
    }
    
    func reloadCategories() async {
            let items = await formService.getCategories()
            await MainActor.run {
                self.categories = items
            }
    }
    
    func reloadAccounts() async {
        let items = await formService.getAccounts()
        await MainActor.run {
            self.accounts = items
        }
    }
    
    func reloadTotals() async {
        let calendar = Calendar.current
        let now = AppClock.now
        let firstMonthDay = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        let from = firstMonthDay.timeIntervalSince1970
        let to = now.timeIntervalSince1970
        
        do {
            let totals = try await transactionRepo.fetchTotals(from: from, to: to)
            await MainActor.run {
                self.totals = totals
            }
        } catch {
            // Handle or log the error as appropriate for your app
            print("Failed to fetch totals: \(error)")
        }
    }
}
