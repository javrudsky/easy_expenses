import SwiftUI
import Observation

/// Whether the on-device model is analyzing a recording. It's shared through the
/// environment because the overlay must cover the whole app, including the tab bar.
@MainActor @Observable
final class InputAnalysisState {
    var isAnalyzing = false
    @ObservationIgnored var cancel: @MainActor () -> Void = {}
}

struct InputAnalysisOverlayHost: View {
    @Environment(InputAnalysisState.self) private var state

    var body: some View {
        ZStack {
            if state.isAnalyzing {
                InputAnalysisOverlay(onCancel: state.cancel)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: state.isAnalyzing)
    }
}

/// Centered card over the dimmed app. The dimming keeps the app visible but takes every
/// touch, so cancelling is the only available action while the model is working.
struct InputAnalysisOverlay: View {
    let onCancel: @MainActor () -> Void

    // Placeholder artwork: replace it with the final Argi character here.
    private let imageName = "argi_waiting"

    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 130, maxHeight: 130)
                    .accessibilityHidden(true)

                ProgressView()
                    .controlSize(.large)

                Text("Analyzing your transaction…")
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)

                Button("Cancel", role: .cancel, action: onCancel)
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .accessibilityIdentifier("analysis.cancelButton")
            }
            .padding(24)
            .frame(maxWidth: 300)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))
            .padding(24)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityIdentifier("analysis.overlay")
    }
}

#Preview {
    InputAnalysisOverlay(onCancel: {})
}
