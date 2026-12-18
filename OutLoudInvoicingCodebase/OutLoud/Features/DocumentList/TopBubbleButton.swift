import OutLoudDomain
import SwiftUI

/// Feeds the list's movement to `TopBubble` and publishes only whether it is revealed, so the
/// list is not drawn again on every frame of a scroll.
@Observable
final class TopBubbleTracker {
    private(set) var isRevealed = false
    private(set) var isFolded = false
    @ObservationIgnored private var rules = TopBubble()
    @ObservationIgnored private var restTimer: Task<Void, Never>?

    func scrolled(to offset: Double, end: Double) {
        rules.scrolled(to: offset, end: end)
        // A last movement can land after the list reports rest; the wait starts then, not never.
        if !rules.waitsToHide {
            stopWaiting()
        } else if restTimer == nil {
            startWaiting()
        }
        publish()
    }

    /// The bubble goes a moment after the list comes to rest; a finger or new movement stops the wait.
    func motionChanged(_ motion: TopBubble.Motion) {
        rules.motionChanged(motion)
        stopWaiting()
        if rules.waitsToHide { startWaiting() }
    }

    func tapped() {
        stopWaiting()
        rules.tapped()
        publish()
    }

    private func startWaiting() {
        restTimer = Task { [weak self] in
            try? await Task.sleep(for: .seconds(TopBubble.idleSeconds))
            guard !Task.isCancelled, let self else { return }
            restTimer = nil
            rules.restedLongEnough()
            publish()
        }
    }

    private func stopWaiting() {
        restTimer?.cancel()
        restTimer = nil
    }

    func isShown(listOnScreen: Bool, toastShows: Bool, keyboardUp: Bool, voiceOver: Bool) -> Bool {
        // The rules hold the answer; reading these two is what redraws the bubble when it changes.
        _ = (isRevealed, isFolded)
        return rules.isShown(
            listOnScreen: listOnScreen, toastShows: toastShows, keyboardUp: keyboardUp, voiceOver: voiceOver)
    }

    private func publish() {
        if isRevealed != rules.isRevealed { isRevealed = rules.isRevealed }
        if isFolded != rules.isFolded { isFolded = rules.isFolded }
    }
}

/// Back to the top of the Documents list (LIST-13): a small floating button above Search and New,
/// shown while the person scrolls back up. It shares the bottom spot with the Undo message,
/// which always wins.
struct TopBubbleButton: View {
    @Environment(AppModel.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    let tracker: TopBubbleTracker
    let listOnScreen: Bool
    let keyboardUp: Bool
    let action: () -> Void

    var body: some View {
        let shown = tracker.isShown(
            listOnScreen: listOnScreen, toastShows: app.toast != nil, keyboardUp: keyboardUp, voiceOver: voiceOver)
        ZStack {
            if shown {
                Button {
                    tracker.tapped()
                    action()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up")
                        Text("Top")
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Palette.accent)
                }
                .buttonStyle(.glass)
                .accessibilityLabel("Scroll to top")
                .accessibilityInputLabels(["Top", "Scroll to top"])
                .accessibilityIdentifier("list-top-button")
                .padding(.bottom, 12)
                .transition(reduceMotion ? .identity : .opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: shown)
    }
}
