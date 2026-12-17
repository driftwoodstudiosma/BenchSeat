import SwiftUI

/// What Command-P and Shift-Command-P do in the editor and in Preview (ADAPT-04), published by
/// those screens. A finished document publishes nothing: a focused value on its screen sends an
/// earlier version opened over it back to the current one, so the Router says when one is in front.
struct DocumentCommands: Equatable {
    /// The screen and document the commands belong to. The closures are made again on every
    /// redraw; comparing them would make each redraw a new focused value, which updates the
    /// scene's commands and with them the navigation in front.
    var key: String
    var printTitle: String
    var print: (@MainActor () -> Void)? = nil
    var preview: (@MainActor () -> Void)? = nil

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.key == rhs.key && lhs.printTitle == rhs.printTitle && (lhs.print == nil) == (rhs.print == nil)
            && (lhs.preview == nil) == (rhs.preview == nil)
    }
}

extension FocusedValues {
    @Entry var documentCommands: DocumentCommands?
}

/// In the menu iOS shows while Command is held, and in the menu bar where there is one.
struct PrintCommands: Commands {
    let app: AppModel
    @FocusedValue(\.documentCommands) private var published

    private var commands: DocumentCommands? {
        if let published { return published }
        let router = app.router
        guard app.canPrint, router.sheet == nil else { return nil }
        let id: UUID
        if let earlier = router.earlierVersion {
            id = earlier
        } else if router.pushed == nil, let current = router.selection?.documentID {
            id = current
        } else {
            return nil
        }
        return DocumentCommands(
            key: "document-\(id)", printTitle: String(localized: "Print"),
            print: { [app] in Task { await app.printDocument(id) } })
    }

    var body: some Commands {
        CommandGroup(replacing: .printItem) {
            Button(commands?.printTitle ?? String(localized: "Print")) { commands?.print?() }
                .keyboardShortcut("p")
                .disabled(commands?.print == nil)
            Button("Preview") { commands?.preview?() }
                .keyboardShortcut("p", modifiers: [.command, .shift])
                .disabled(commands?.preview == nil)
        }
    }
}
