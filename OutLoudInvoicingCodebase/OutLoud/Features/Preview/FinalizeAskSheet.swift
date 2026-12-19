import OutLoudDomain
import SwiftUI

/// The questions asked before the finalize confirmation (SEND-10): unfinished lines (screen
/// 25i), then a missing business name or customer (screens 25d, 25g, 25h). One question and two
/// buttons. There is no Cancel: a swipe down goes back to the preview and finalizes nothing,
/// the same as the second button.
struct FinalizeAskSheet: View {
    enum Step: Equatable {
        case unfinishedLines
        case names
    }

    @Environment(AppModel.self) private var app
    let question: FinalizeQuestion
    let step: Step
    let choose: (FinalizePrompt.Action) -> Void

    private var title: String { step == .names ? question.nameTitle : question.unfinishedTitle }
    private var actions: [FinalizePrompt.Action] {
        step == .names ? question.prompt.nameActions : question.prompt.unfinishedActions
    }
    private var message: String? { step == .names ? question.nameMessage(locale: app.locale) : nil }
    /// The UI tests tell the two questions apart by these.
    private var idPrefix: String { step == .names ? "name" : "unfinished" }
    @State private var height: CGFloat = 300
    @AccessibilityFocusState private var titleFocused: Bool

    var body: some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($titleFocused)
                .accessibilityIdentifier("\(idPrefix)-question")
                .padding(.top, 28)
            if let message {
                Text(message)
                    .font(.body)
                    .foregroundStyle(Palette.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(Array(actions.enumerated()), id: \.offset) { index, action in
                let label = question.label(for: action, today: app.now, calendar: app.calendar, locale: app.locale)
                if index == 0 {
                    Button(label) { choose(action) }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("\(idPrefix)-finalize")
                        .padding(.top, 8)
                } else if action == .finalizeAndStopAsking {
                    // Plain words in action blue: Finalize stays the one filled button (SEND-10).
                    Button(label) { choose(action) }
                        .font(.body)
                        .foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .accessibilityIdentifier("name-stop-asking")
                } else {
                    Button(label) { choose(action) }
                        .font(.headline)
                        .foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .accessibilityIdentifier(step == .names ? "name-add" : "unfinished-fix")
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .onGeometryChange(for: CGFloat.self) {
            $0.size.height
        } action: {
            height = $0
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Palette.background)
        // Only as tall as the question, at any text size.
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .onAppear { titleFocused = true }
    }
}
