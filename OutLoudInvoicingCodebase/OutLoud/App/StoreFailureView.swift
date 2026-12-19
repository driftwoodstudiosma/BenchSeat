import SwiftUI

/// Shown when the store did not open (ERR-06). The full recovery screen comes with sync (M9);
/// until then this offers the one thing that can help, trying again, and the diagnostics a
/// support message asks for. Nothing here deletes or resets anything.
struct StoreFailureView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Label("Couldn't Open Your Documents", systemImage: "exclamationmark.triangle")
            } actions: {
                Button("Try Again") { app.retryOpeningStore() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("store-try-again")
            }
            .background(Palette.background)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Share Diagnostics", systemImage: "square.and.arrow.up") {
                            Task { await app.shareDiagnostics() }
                        }
                    } label: {
                        Label("More", systemImage: "ellipsis")
                    }
                    .accessibilityIdentifier("store-more-menu")
                }
            }
        }
        .background { SharePresenter(app: app, item: app.shareItem) }
    }
}
