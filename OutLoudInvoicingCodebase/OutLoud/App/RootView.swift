import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        if let container = app.container {
            content.modelContainer(container)
        } else {
            // The full recovery screen (ERR-06, screen 03b) comes with sync in M9.
            ContentUnavailableView("Couldn't open your documents", systemImage: "exclamationmark.triangle")
        }
    }

    private var content: some View {
        @Bindable var app = app
        @Bindable var router = app.router
        return NavigationSplitView {
            DocumentListView()
        } detail: {
            NavigationStack {
                if let route = router.selection {
                    DocumentDetailView(route: route)
                } else {
                    Palette.background.ignoresSafeArea()
                }
            }
        }
        .sheet(item: $router.sheet) { sheet in
            switch sheet {
            case .newDocument: NewDocumentSheet()
            case .sampleEstimate: SampleEstimateView()
            }
        }
        .overlay(alignment: .bottom) { ToastHost() }
        .alert("Couldn't save that change", isPresented: failedBinding, presenting: app.failedAction) { failed in
            Button("Try Again") { Task { await failed.retry() } }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var failedBinding: Binding<Bool> {
        Binding(get: { app.failedAction != nil }, set: { if !$0 { app.failedAction = nil } })
    }
}
