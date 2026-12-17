import SwiftUI

@main
struct OutLoudApp: App {
    @State private var appModel = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appModel)
        }
        .commands { PrintCommands(app: appModel) }
    }
}
