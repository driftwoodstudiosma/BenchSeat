import SwiftUI

/// What Shift-Command-P does in the editor (ADAPT-04), published by it; a draft never prints,
/// so it offers no Command-P or Command-S. A finished document publishes nothing: a focused value on its screen sends an
/// earlier version opened over it back to the current one, so the Router says when one is in front.
struct DocumentCommands: Equatable {
    /// The screen and document the commands belong to. The closures are made again on every
    /// redraw; comparing them would make each redraw a new focused value, which updates the
    /// scene's commands and with them the navigation in front.
    var key: String
    var print: (@MainActor () -> Void)? = nil
    var save: (@MainActor () -> Void)? = nil
    var preview: (@MainActor () -> Void)? = nil
    var duplicate: (@MainActor () -> Void)? = nil

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.key == rhs.key && (lhs.print == nil) == (rhs.print == nil)
            && (lhs.save == nil) == (rhs.save == nil) && (lhs.preview == nil) == (rhs.preview == nil)
            && (lhs.duplicate == nil) == (rhs.duplicate == nil)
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
        guard router.sheet == nil else { return nil }
        let id: UUID
        if let earlier = router.earlierVersion {
            id = earlier
        } else if router.pushed == nil, let current = router.selection?.documentID {
            id = current
        } else {
            return nil
        }
        var commands = DocumentCommands(key: "document-\(id)")
        if app.canPrint { commands.print = { [app] in Task { await app.printDocument(id) } } }
        commands.save = { [app] in Task { await app.saveToFiles(id) } }
        // The same customer, as the first of Duplicate's two choices (NEW-07, ADAPT-04).
        commands.duplicate = { [app] in Task { await app.duplicateForSameCustomer(id) } }
        return commands
    }

    var body: some Commands {
        CommandGroup(replacing: .saveItem) {
            Button("Save to Files") { commands?.save?() }
                .keyboardShortcut("s")
                .disabled(commands?.save == nil)
        }
        CommandGroup(after: .newItem) {
            Button("Duplicate") { commands?.duplicate?() }
                .keyboardShortcut("d")
                .disabled(commands?.duplicate == nil)
        }
        CommandGroup(replacing: .printItem) {
            Button("Print") { commands?.print?() }
                .keyboardShortcut("p")
                .disabled(commands?.print == nil)
            Button("Preview") { commands?.preview?() }
                .keyboardShortcut("p", modifiers: [.command, .shift])
                .disabled(commands?.preview == nil)
        }
    }
}
