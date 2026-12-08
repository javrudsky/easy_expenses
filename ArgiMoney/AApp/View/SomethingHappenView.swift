import SwiftUI

struct SomethingHappenView: View {
    @Environment(\.theme) private var theme
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .symbolRenderingMode(.hierarchical)
                .font(.system(size: 56, weight: .regular))
                .foregroundStyle(theme.statusCaution)
                .accessibilityHidden(true)

            Text("Sorry, something happened")
                .font(.title3)
                .multilineTextAlignment(.center)
                .foregroundStyle(theme.textSecondary)

            Text("Please try again in a moment.")
                .font(.subheadline)
                .foregroundStyle(theme.textSecondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.screenBackground.ignoresSafeArea())
    }
}

#Preview {
    SomethingHappenView()
}
