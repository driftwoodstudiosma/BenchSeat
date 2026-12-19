import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        if let container = app.container {
            content.modelContainer(container)
                // An app kept open for days still removes what is past 30 days (LIFE-08).
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { Task { await app.purgeExpired() } }
                }
        } else {
            StoreFailureView()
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
            case .sample(let kind): SampleDocumentView(kind: kind)
            case .companyProfile: CompanyProfileSheet()
            case .numbering(let kind): NumberingSheetView(kind: kind)
            case .paidOn(let id): PaidOnSheet(id: id)
            }
        }
        .background { SharePresenter(app: app, item: app.shareItem) }
        .background { PrintPresenter(app: app, item: app.printItem) }
        .modifier(SavePresenter())
        .modifier(DocumentQuestions())
        .background { ToastLayer(app: app) }
        .alert("Couldn't Save That Change", isPresented: failedBinding, presenting: app.failedAction) { failed in
            Button("Try Again") { Task { await failed.retry() } }
            Button("Cancel", role: .cancel) {}
        } message: { failed in
            if let message = failed.message { Text(message) }
        }
    }

    private var failedBinding: Binding<Bool> {
        Binding(get: { app.failedAction != nil }, set: { if !$0 { app.failedAction = nil } })
    }
}
