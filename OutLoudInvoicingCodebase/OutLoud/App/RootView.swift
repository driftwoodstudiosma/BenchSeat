import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        if let container = app.container {
            content.modelContainer(container)
        } else {
            // The full recovery screen (ERR-06, screen 03b) comes with sync in M9.
            ContentUnavailableView("Couldn't Open Your Documents", systemImage: "exclamationmark.triangle")
        }
    }

    private var content: some View {
        @Bindable var app = app
        @Bindable var router = app.router
        return NavigationSplitView {
            NavigationStack(path: $router.settingsPath) {
                DocumentListView()
                    .navigationDestination(for: SettingsRoute.self) { SettingsDestination(route: $0) }
            }
        } detail: {
            NavigationStack {
                Group {
                    if let route = router.selection {
                        // A new route is a new screen: nothing of the last document's editor carries over.
                        DocumentDetailView(route: route).id(route)
                    } else {
                        Palette.background.ignoresSafeArea()
                    }
                }
                .navigationDestination(item: $router.pushed) { step in
                    switch step {
                    case .preview(let id): PreviewView(id: id)
                    case .previousVersions(let id): PreviousVersionsView(id: id)
                    }
                }
            }
        }
        .sheet(item: $router.sheet, onDismiss: { router.sheetClosed() }) { sheet in
            switch sheet {
            case .newDocument: NewDocumentSheet()
            case .chooseEstimate: NewDocumentSheet(startsAtPicker: true)
            case .sample(let kind, let canStart): SampleDocumentView(kind: kind, canStart: canStart)
            case .companyProfile: CompanyProfileSheet()
            case .finalized(let id): FinalizedSheet(id: id)
            }
        }
        .background { SharePresenter(app: app, item: app.shareItem) }
        .modifier(DocumentQuestions())
        .overlay(alignment: .bottom) { ToastHost() }
        .alert("Couldn't Save That Change", isPresented: failedBinding, presenting: app.failedAction) { failed in
            Button("Try Again") { Task { await failed.retry() } }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var failedBinding: Binding<Bool> {
        Binding(get: { app.failedAction != nil }, set: { if !$0 { app.failedAction = nil } })
    }
}
