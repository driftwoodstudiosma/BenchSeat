import OutLoudDomain
import SwiftUI

/// Finalizing without a business name or a customer (SEND-10, screens 25d, 25g, 25h): one
/// question and two buttons. There is no Cancel: a swipe down goes back to the preview and
/// finalizes nothing, the same as the second button.
struct MissingNameSheet: View {
    @Environment(AppModel.self) private var app
    let question: FinalizeQuestion
    let choose: (FinalizePrompt.Action) -> Void
    @State private var height: CGFloat = 300
    @AccessibilityFocusState private var titleFocused: Bool

    var body: some View {
        VStack(spacing: 12) {
            Text(question.nameTitle)
                .font(.title3.bold())
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($titleFocused)
                .accessibilityIdentifier("name-question")
                .padding(.top, 28)
            if let message = question.nameMessage(locale: app.locale) {
                Text(message)
                    .font(.body)
                    .foregroundStyle(Palette.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(Array(question.prompt.nameActions.enumerated()), id: \.offset) { index, action in
                let label = question.label(for: action, today: app.now, calendar: app.calendar, locale: app.locale)
                if index == 0 {
                    Button(label) { choose(action) }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("name-finalize")
                        .padding(.top, 8)
                } else {
                    Button(label) { choose(action) }
                        .font(.headline)
                        .foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .accessibilityIdentifier("name-add")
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
