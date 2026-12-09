import Foundation
import Testing
@testable import ArgiMoneyPremium

private actor FakeTranscriber: AudioTranscriber {
    private(set) var events: [String] = []
    private var holdStart = false
    private var transcript: String? = "I spent 5"
    private var startGate: CheckedContinuation<Void, Never>?
    private var hangOnStop = false
    private var continuation: AsyncStream<AudioTranscriberResult>.Continuation?

    func setHoldStart(_ hold: Bool) { holdStart = hold }
    func setTranscript(_ text: String?) { transcript = text }
    func setHangOnStop(_ hang: Bool) { hangOnStop = hang }

    func releaseStart() {
        startGate?.resume()
        startGate = nil
    }

    func start() async throws -> AsyncStream<AudioTranscriberResult>? {
        events.append("start.begin")
        if holdStart {
            await withCheckedContinuation { startGate = $0 }
        }
        let (stream, continuation) = AsyncStream.makeStream(of: AudioTranscriberResult.self)
        self.continuation = continuation
        events.append("start.end")
        return stream
    }

    /// Like the real transcriber, stopping only ends a stream that already exists.
    func stop() async {
        events.append("stop")
        if hangOnStop {
            try? await Task.sleep(for: .seconds(60))
        }
        if let transcript {
            continuation?.yield(AudioTranscriberResult(text: transcript, isFinal: true))
        }
        continuation?.finish()
        continuation = nil
    }
}

private actor FakeParser: InputParser {
    private(set) var callCount = 0

    func buildTransactionFrom(text: String,
                              categories: [ArgiMoneyPremium.Category],
                              accounts: [Account],
                              defaults: TransactionDefaults) async throws -> Transaction {
        callCount += 1
        // Slow enough for a cancel to land while parsing, as the real model would be.
        try? await Task.sleep(for: .milliseconds(100))
        return Transaction(id: UUID(), date: defaults.date, category: defaults.expenseCategory,
                           detail: text, transactionType: .expense, account: defaults.account, amount: 5)
    }
}

@MainActor
private final class FakeFormService: TransactionFormViewService {
    let account = Account(name: "Cash", imageName: "creditcard.fill", rgbColor: "0.29, 0.52, 1.0, 1.0")
    func getCategories() async -> [ArgiMoneyPremium.Category] { [] }
    func getAccounts() async -> [Account] { [account] }
}

@MainActor
@Suite("Audio recording view model tests")
struct AudioRecordingViewModelTests {
    private let transcriber = FakeTranscriber()
    private let parser = FakeParser()
    private let formService = FakeFormService()

    private func makeViewModel() -> DefaultAudioRecordingViewModel {
        let dataStore = DataStore(transactionRepo: FakeTransactionRepository(),
                                  categoryRepo: FakeCategoryRepository(),
                                  accountRepo: FakeAccountRepository())
        let suite = "AudioRecordingViewModelTests.\(UUID().uuidString)"
        return DefaultAudioRecordingViewModel(
            analyzer: transcriber,
            inputParser: parser,
            formService: formService,
            dataStore: dataStore,
            appValues: DefaultAppValues(valueStore: DefaultValueStore(suiteName: suite))
        )
    }

    private func waitUntil(timeout: Duration = .seconds(2),
                           _ condition: @MainActor () async -> Bool) async -> Bool {
        let deadline = ContinuousClock.now + timeout
        while ContinuousClock.now < deadline {
            if await condition() { return true }
            try? await Task.sleep(for: .milliseconds(10))
        }
        return await condition()
    }

    @Test
    func loadsAccountsOnInit() async {
        let viewModel = makeViewModel()

        #expect(await waitUntil { viewModel.accounts == [formService.account] })
    }

    @Test
    func stopDuringStartStopsTheMicrophoneOnceStartFinishes() async {
        let viewModel = makeViewModel()
        await transcriber.setHoldStart(true)

        viewModel.startRecording()
        #expect(await waitUntil { await transcriber.events.contains("start.begin") })
        viewModel.stopRecording()
        try? await Task.sleep(for: .milliseconds(50))
        await transcriber.releaseStart()

        #expect(await waitUntil { await transcriber.events.last == "stop" })
        #expect(await waitUntil { !viewModel.isRecording })
        let events = await transcriber.events
        #expect(events == ["start.begin", "start.end", "stop"])
    }

    @Test
    func canRecordAgainAfterQuickTap() async {
        let viewModel = makeViewModel()
        await transcriber.setHoldStart(true)
        viewModel.startRecording()
        #expect(await waitUntil { await transcriber.events.contains("start.begin") })
        viewModel.stopRecording()
        try? await Task.sleep(for: .milliseconds(50))
        await transcriber.releaseStart()
        #expect(await waitUntil { !viewModel.isRecording })
        await transcriber.setHoldStart(false)
        viewModel.showTransactionForm = false

        viewModel.startRecording()
        #expect(await waitUntil { await transcriber.events.filter { $0 == "start.end" }.count == 2 })
        #expect(viewModel.isRecording)
        viewModel.stopRecording()

        #expect(await waitUntil { viewModel.showTransactionForm })
    }

    @Test
    func buttonLeavesRecordingStateEvenIfTheMicrophoneTakesLongToStop() async {
        let viewModel = makeViewModel()
        await transcriber.setHangOnStop(true)

        viewModel.startRecording()
        #expect(await waitUntil { await transcriber.events.contains("start.end") })
        viewModel.stopRecording()

        #expect(!viewModel.isRecording)
    }

    @Test
    func pressWhileTheMicrophoneIsStillStartingRecordsAfterItStops() async {
        let viewModel = makeViewModel()
        await transcriber.setHoldStart(true)
        await transcriber.setTranscript(nil)
        viewModel.startRecording()
        #expect(await waitUntil { await transcriber.events.contains("start.begin") })
        viewModel.stopRecording()

        viewModel.startRecording()
        #expect(viewModel.isRecording)
        await transcriber.setHoldStart(false)
        await transcriber.releaseStart()

        #expect(await waitUntil { await transcriber.events.filter { $0 == "start.end" }.count == 2 })
        #expect(viewModel.isRecording)
    }

    @Test
    func stoppingNormallyOpensTheForm() async {
        let viewModel = makeViewModel()

        viewModel.startRecording()
        #expect(await waitUntil { await transcriber.events.contains("start.end") })
        viewModel.stopRecording()

        #expect(await waitUntil { viewModel.showTransactionForm })
        #expect(viewModel.pendingTransaction != nil)
        #expect(!viewModel.isRecording)
    }

    @Test
    func recordingWithoutSpeechShowsHoldHintUntilTheNextRecording() async {
        let viewModel = makeViewModel()
        await transcriber.setTranscript(nil)

        viewModel.startRecording()
        #expect(await waitUntil { await transcriber.events.contains("start.end") })
        viewModel.stopRecording()

        #expect(await waitUntil { viewModel.showsHoldHint })
        #expect(!viewModel.showTransactionForm)
        #expect(!viewModel.isError)

        viewModel.startRecording()
        #expect(!viewModel.showsHoldHint)
    }

    @Test
    func cancellingDuringAnalysisClosesTheOverlayAndDoesNotOpenTheForm() async {
        let viewModel = makeViewModel()

        viewModel.startRecording()
        #expect(await waitUntil { await transcriber.events.contains("start.end") })
        viewModel.stopRecording()
        #expect(await waitUntil { viewModel.isAnalyzing })

        viewModel.cancelRecording()

        #expect(!viewModel.isAnalyzing)
        try? await Task.sleep(for: .milliseconds(400))
        #expect(!viewModel.isAnalyzing)
        #expect(!viewModel.showTransactionForm)
        #expect(viewModel.pendingTransaction == nil)
    }

    @Test
    func cancellingDoesNotOpenTheForm() async {
        let viewModel = makeViewModel()

        viewModel.startRecording()
        #expect(await waitUntil { await transcriber.events.contains("start.end") })
        viewModel.cancelRecording()

        #expect(await waitUntil { !viewModel.isRecording })
        try? await Task.sleep(for: .milliseconds(400))
        #expect(!viewModel.showTransactionForm)
        #expect(viewModel.pendingTransaction == nil)
    }
}
