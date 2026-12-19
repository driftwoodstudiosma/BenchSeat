import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import SwiftUI

enum PageField: Hashable {
    case customer, jobName, address, phone, email, notes
}

/// The editor (section 6): the document as a page, with lines edited in a sheet. The page is
/// native text laid out for the screen; only Preview and the PDF are drawn from the page model (TD-08).
struct EditorView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.undoManager) private var undoManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Bindable var model: EditorModel
    let profile: CompanyProfile?

    @State private var jobDetailsOpen = false
    @State private var showsCalendar = false
    @State private var showsContacts = false
    @FocusState private var focus: PageField?
    /// The phone is a UIKit field, outside the focus state.
    @State private var phoneIsEditing = false
    /// The line sheet's content with the keyboard down, and the room the screen has for a sheet (LINE-01).
    @State private var lineSheetContentHeight: CGFloat = 0
    @State private var sheetRoom: CGFloat = 0
    @State private var lineSheetDetent: PresentationDetent = .fraction(0.6)

    private var term: DocumentTerm { model.fixedTerm ?? profile?.documentTerm ?? .estimate }
    private var laborWord: LaborWord { profile?.laborWord ?? .labor }
    private var paperWidth: CGFloat { (profile?.paperSize ?? .letter).pointSize.width }

    private var commands: DocumentCommands {
        let model = model
        return DocumentCommands(key: "editor-\(model.id)", preview: { Task { await model.preview() } })
    }

    var body: some View {
        GeometryReader { geometry in
            // The page is never wider than the real page, and sits in the middle of its pane (EDIT-01).
            let margin = max(14, (geometry.size.width - paperWidth) / 2)
            ScrollViewReader { proxy in
                List {
                    if let note = model.newerSourceNote {
                        Text(note)
                            .font(.footnote)
                            .foregroundStyle(Palette.secondary)
                            .accessibilityIdentifier("newer-source-note")
                            .listRowInsets(EdgeInsets(top: 8, leading: margin, bottom: 4, trailing: margin))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                    }
                    if let original = model.original {
                        VersionBanner(original: original, detailsChanged: model.businessDetailsChanged) {
                            Task { await app.discardVersion(model.id, returningTo: original.id) }
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: margin, bottom: 4, trailing: margin))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                    EditorPage(
                        model: model, profile: profile, term: term, laborWord: laborWord, margin: margin,
                        visibleHeight: geometry.size.height, jobDetailsOpen: $jobDetailsOpen,
                        showsCalendar: $showsCalendar, showsContacts: $showsContacts,
                        focus: $focus, phoneIsEditing: $phoneIsEditing)
                    // Room under the last line, so any line can sit above the open sheet (LINE-01).
                    // A row, because a List's content margins give it nothing more to scroll.
                    if compactLineSheet.wrappedValue {
                        Color.clear
                            .frame(height: lineSheetRestingHeight ?? geometry.size.height * 0.5)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .accessibilityHidden(true)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .scrollDismissesKeyboard(.interactively)
                // The domain bar floats over the page; keyboard avoidance counts only the keyboard,
                // so this keeps Customer Email above the bar too (EDIT-16).
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if focus == .email { Color.clear.frame(height: 60).accessibilityHidden(true) }
                }
                .environment(\.defaultMinListRowHeight, 1)
                .onChange(of: model.scrollTarget) { _, target in
                    guard let target else { return }
                    model.scrollTarget = nil
                    Task {
                        // After the room under the list for the sheet is in place, or there is
                        // nothing to scroll into.
                        try? await Task.sleep(for: .milliseconds(350))
                        withAnimation {
                            switch target {
                            // Above the sheet while it is up, so the row can be watched as it fills (EDIT-09).
                            // A List places .top reliably; a point anchor such as 25% it does not.
                            case .line(let id):
                                proxy.scrollTo(id, anchor: compactLineSheet.wrappedValue ? .top : .center)
                            // To the top, so the suggestions under the field stay above the keyboard.
                            case .field(let field): proxy.scrollTo(field, anchor: .top)
                            }
                        }
                    }
                }
            }
            // The room for the line sheet, measured as if the keyboard were down: measured with it,
            // the sheet's heights would change as the keyboard comes and goes, and a swipe down
            // would land the sheet back at its rest instead of closing it.
            .background {
                Color.clear
                    .ignoresSafeArea(.keyboard)
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.height + $0.safeAreaInsets.bottom }) {
                        sheetRoom = $0
                    }
            }
        }
        .background(Palette.background)
        .safeAreaBar(edge: .bottom) {
            if focus == nil { bottomBar }
        }
        // Before the title and toolbar, which belong to the document pane and not to the line panel.
        .inspector(isPresented: regularLineSheet) {
            // SwiftUI builds an inspector's content even while it is closed, and on iPhone it never
            // opens: a hidden second sheet would redraw with every keystroke in the real one.
            if sizeClass == .regular {
                LineSheet(model: model, laborWord: laborWord, term: term)
            }
        }
        // Shift-Command-P opens Preview. A draft never prints, so Command-P stays dimmed (SEND-07).
        .focusedSceneValue(\.documentCommands, commands)
        .navigationTitle(model.isStored ? model.kind.title(term) : model.kind.newTitle(term))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    // The bottom bar steps aside while a field has the cursor; this stays (EDIT-02).
                    Section {
                        Button("Preview", systemImage: "eye") { Task { await model.preview() } }
                            .disabled(model.content.lines.isEmpty)
                    }
                    Section {
                        Button("Delete Draft", systemImage: "trash", role: .destructive) { deleteDraft() }
                    }
                } label: {
                    Label("More", systemImage: "ellipsis")
                }
            }
            // No Done bar over the keyboard for the page's fields: the checkmark, return, a tap on
            // the page or a scroll ends editing (EDIT-02). The line sheet has its own (LINE-02).
            // The one bar is Customer Email's domain buttons, until an @ is typed (EDIT-16; EditorPage).
            if focus != nil || phoneIsEditing {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", systemImage: "checkmark", role: .confirm) {
                        focus = nil
                        Keyboard.dismiss()
                    }
                    .accessibilityIdentifier("keyboard-done")
                }
            }
        }
        // onDismiss runs once the sheet has finished sliding away: the added line scrolls into view then.
        // Its tint began to fade as the sheet started to close (EDIT-10).
        .sheet(isPresented: compactLineSheet, onDismiss: lineSheetClosed) {
            LineSheet(model: model, laborWord: laborWord, term: term, contentHeight: $lineSheetContentHeight)
                .presentationDetents(lineSheetDetents, selection: $lineSheetDetent)
                .presentationBackgroundInteraction(.enabled(upThrough: restingDetent))
                .presentationDragIndicator(.visible)
        }
        .onChange(of: restingDetent) { _, resting in
            if lineSheetDetent != .large { lineSheetDetent = resting }
        }
        .onChange(of: regularLineSheet.wrappedValue) { _, open in
            // The inspector has no onDismiss; its close animation is about this long.
            if !open {
                Task {
                    try? await Task.sleep(for: .milliseconds(350)); lineSheetClosed()
                }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: model.addedLine) { _, added in added != nil }
        .onChange(of: reduceMotion, initial: true) { _, reduce in model.reduceMotion = reduce }
        .background { BackButtonTitle(title: String(localized: "Edit")) }
        .background {
            ContactPicker(isPresented: $showsContacts) { name, phone, email in
                model.fillCustomer(name: name, phone: phone, email: email)
            }
        }
        .onChange(of: model.content) { old, _ in model.contentChanged(from: old) }
        .onChange(of: focus) { _, field in
            model.addressFocusChanged(field == .address)
            if field != .address { model.clearAddressSuggestions() }
            if field == .email { model.emailFocused() }
            if field == .customer || field == .address { model.scrollTarget = field.map(ScrollTarget.field) }
        }
        // Add Customer and Add Them First at finalize (SEND-10).
        .onChange(of: app.router.customerNameFocus, initial: true) { _, id in
            guard id == model.id else { return }
            app.router.customerNameFocus = nil
            model.scrollTarget = .field(.customer)
            Task {
                // The preview has to finish sliding away before the field can take the cursor.
                try? await Task.sleep(for: .milliseconds(500))
                focus = .customer
            }
        }
        .onChange(of: app.router.unfinishedLineFocus, initial: true) { _, id in
            guard id == model.id else { return }
            app.router.unfinishedLineFocus = nil
            // Closed while Preview still covers the page: they came back for the lines (EDIT-04).
            jobDetailsOpen = false
            focus = nil
            Task {
                // The preview has to finish sliding away before the sheet can rise.
                try? await Task.sleep(for: .milliseconds(500))
                model.openFirstUnfinishedLine()
            }
        }
        .onChange(of: profile?.taxSettingsData) {
            if let profile { model.taxSettings = profile.taxSettings }
        }
        .onChange(of: scenePhase) { _, phase in leftScreen(phase) }
        .onDisappear { Task { await model.leave() } }
    }

    private func leftScreen(_ phase: ScenePhase) {
        guard phase != .active else { return }
        BackgroundSave.run { [model] in await model.leave() }
    }

    /// Preview is the one tinted button, full width; Describe the job sits beside it in builds
    /// that have it (VOICE-01). The bar is pinned by the app, not a toolbar, so the buttons keep
    /// their size and stay under the document in every pose; its glass is the system's, with no
    /// background or divider of its own (VIS-04).
    private var bottomBar: some View {
        HStack(spacing: 10) {
            #if VOICE
                // The voice sheet opens from here once it is built (M7a).
                Button {
                } label: {
                    Label("Describe the Job", systemImage: "mic").pinnedBarLabel()
                }
                .barLabelledAction()
            #endif
            Button {
                Task { await model.preview() }
            } label: {
                Text("Preview").pinnedBarLabel(fills: true)
            }
            .barMainAction()
            .disabled(model.content.lines.isEmpty)
            .accessibilityIdentifier("preview-button")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private func deleteDraft() {
        Task {
            // A new document that was never saved has nothing to delete (NEW-03).
            if model.isStored { await app.deleteDraft(model.id) } else { app.router.close() }
        }
    }

    /// The sheet rests at the height of its content, so dragging it up shows no blank space.
    /// Full height is offered only when the content is taller than the room, as at the largest
    /// text sizes (LINE-01). Measured from the container, never from the device (ADAPT-05).
    private var lineSheetRestingHeight: CGFloat? {
        guard lineSheetContentHeight > 0, sheetRoom > 0 else { return nil }
        return min(lineSheetContentHeight, sheetRoom)
    }

    private var restingDetent: PresentationDetent {
        lineSheetRestingHeight.map { .height($0) } ?? .fraction(0.6)
    }

    private var lineSheetDetents: Set<PresentationDetent> {
        lineSheetContentHeight > sheetRoom && sheetRoom > 0 ? [restingDetent, .large] : [restingDetent]
    }

    private var compactLineSheet: Binding<Bool> {
        Binding(
            get: { model.openLineID != nil && sizeClass != .regular },
            set: { if !$0, sizeClass != .regular { model.closeLine() } })
    }

    private var regularLineSheet: Binding<Bool> {
        Binding(
            get: { model.openLineID != nil && sizeClass == .regular },
            set: { if !$0, sizeClass == .regular { model.closeLine() } })
    }

    /// Scrolls the added line into view, starts its tint's clock and says what was added (A11Y-02).
    private func lineSheetClosed() {
        guard model.lineDraft == nil else { return }
        if let added = model.addedLine {
            let amount = added.amount.hasAmount ? model.money(added.amount.amount(in: model.currency).amount) : ""
            // An unfinished line says what it needs: Line 4 added, needs hours and a price (VAL-04).
            let note = model.unfinishedNote(added.amount).map { $0.prefix(1).lowercased() + $0.dropFirst() }
            let detail = note ?? amount
            let words =
                detail.isEmpty
                ? String(localized: "Line \(added.number) added")
                : String(localized: "Line \(added.number) added, \(detail)")
            AccessibilityNotification.Announcement(words).post()
        }
        model.sheetDidClose()
    }
}

/// Opens the draft a route names and hands it to the editor.
struct EditorScreen: View {
    @Environment(AppModel.self) private var app
    let route: DetailRoute
    let profile: CompanyProfile?
    @State private var model: EditorModel?

    var body: some View {
        Group {
            if let model {
                EditorView(model: model, profile: profile)
            } else {
                Palette.background.ignoresSafeArea()
            }
        }
        .task {
            guard model == nil, let draft = await app.draft(for: route) else { return }
            model = EditorModel(draft, taxSettings: profile?.taxSettings ?? .initial(label: ""), app: app)
        }
    }
}

/// Above the page of a version draft, never printed (LIFE-05): what happens to the original,
/// and Discard, which deletes the draft as Delete Draft does.
private struct VersionBanner: View {
    let original: VersionOriginal
    /// The business details differ from the ones the original printed: the new version prints today's.
    let detailsChanged: Bool
    let discard: () -> Void

    private var words: String {
        let banner = LifecycleWords.versionBanner(
            original.number, OriginalUntilFinalized(originalState: original.state))
        guard detailsChanged else { return banner }
        return "\(banner) \(String(localized: "Prints your business details as they are now."))"
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(words)
                .font(.subheadline)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("version-banner")
            Button("Discard", action: discard)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.accent)
                .buttonStyle(.borderless)
                .accessibilityIdentifier("version-discard")
        }
        .padding(14)
        .background(Palette.tint, in: .rect(cornerRadius: 12))
    }
}
