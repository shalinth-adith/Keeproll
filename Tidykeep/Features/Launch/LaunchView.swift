import SwiftUI

/// The opening animation on every cold launch after onboarding: a squared-up pile of cards
/// fans out into the Tidykeep mark, the check draws itself, and the screen fades to Home.
/// It lies over Home, which loads underneath. About 1.4 seconds; a tap skips it.
struct LaunchView: View {
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var markVisible = false
    @State private var spread: CGFloat = 0
    @State private var checkProgress: CGFloat = 0
    @State private var nameVisible = false
    @State private var leaving = false

    private static let exitDuration = 0.28

    var body: some View {
        ZStack {
            // Starts as the plain canvas of the system launch screen, so the hand-over is
            // invisible, then takes on Home's glow.
            Color.tidykeep.canvas.ignoresSafeArea()
            TidykeepBackground().opacity(markVisible ? 1 : 0)

            VStack(spacing: Spacing.xl) {
                TidykeepMarkTile(size: 120, spread: spread, checkProgress: checkProgress)
                    .scaleEffect(markVisible || reduceMotion ? 1 : 0.8)
                    .opacity(markVisible ? 1 : 0)
                Text("Tidykeep")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .foregroundStyle(Color.tidykeep.inkPrimary)
                    .offset(y: nameVisible || reduceMotion ? 0 : Spacing.s)
                    .opacity(nameVisible ? 1 : 0)
            }
            .scaleEffect(leaving && !reduceMotion ? 1.08 : 1)
        }
        .opacity(leaving ? 0 : 1)
        .contentShape(Rectangle())
        .onTapGesture { leave() }
        // Decoration only: VoiceOver goes straight to Home.
        .accessibilityHidden(true)
        .task { await play() }
    }

    private func play() async {
        do {
            if reduceMotion {
                // The finished mark, faded in. Nothing moves.
                spread = 1
                checkProgress = 1
                withAnimation(.easeInOut(duration: 0.2)) { markVisible = true; nameVisible = true }
                try await Task.sleep(for: .seconds(0.7))
            } else {
                withAnimation(Motion.standard) { markVisible = true }
                try await Task.sleep(for: .seconds(0.22))
                withAnimation(.spring(response: 0.45, dampingFraction: 0.62)) { spread = 1 }
                withAnimation(Motion.standard.delay(0.08)) { nameVisible = true }
                try await Task.sleep(for: .seconds(0.28))
                withAnimation(.easeOut(duration: 0.25)) { checkProgress = 1 }
                try await Task.sleep(for: .seconds(0.6))
            }
            leave()
        } catch {} // Cancelled: the view is already gone.
    }

    private func leave() {
        guard !leaving else { return }
        withAnimation(.easeIn(duration: Self.exitDuration)) { leaving = true } completion: { onFinish() }
    }
}

#Preview {
    LaunchView {}
}
