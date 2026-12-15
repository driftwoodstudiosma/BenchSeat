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
    /// Tall enough for every field of a line, short enough that the line stays in view above it (screen 17).
    private static let lineSheetDetent = PresentationDetent.fraction(0.6)
    @Environment(AppModel.self) private var app
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.undoManager) private var undoManager
    @Bindable var model: EditorModel
    let profile: CompanyProfile?

    @State private var jobDetailsOpen = false
    @State private var showsCalendar = false
    @State private var showsContacts = false
    @FocusState private var focus: PageField?

    private var term: DocumentTerm { profile?.documentTerm ?? .estimate }
    private var laborWord: LaborWord { profile?.laborWord ?? .labor }
    private var paperWidth: CGFloat { (profile?.paperSize ?? .letter).pointSize.width }

    var body: some View {
        GeometryReader { geometry in
            // The page is never wider than the real page, and sits in the middle of its pane (EDIT-01).
            let margin = max(14, (geometry.size.width - paperWidth) / 2)
            ScrollViewReader { proxy in
                List {
                    if let original = model.original {
                        VersionBanner(original: original) {
                            Task { await app.discardVersion(model.id, returningTo: original.id) }
                        }
                        .listRowInsets(EdgeInsets(top: 8, leading: margin, bottom: 4, trailing: margin))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                    EditorPage(
                        model: model, profile: profile, term: term, laborWord: laborWord, margin: margin,
                        jobDetailsOpen: $jobDetailsOpen, showsCalendar: $showsCalendar, showsContacts: $showsContacts,
                        focus: $focus)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .scrollDismissesKeyboard(.interactively)
                .environment(\.defaultMinListRowHeight, 1)
                // Room under the last line, so any line can sit above the open sheet (LINE-01).
                .contentMargins(
                    .bottom, compactLineSheet.wrappedValue ? geometry.size.height * 0.5 : 0, for: .scrollContent
                )
                .onChange(of: model.scrollTarget) { _, target in
                    guard let target else { return }
                    withAnimation {
                        switch target {
                        case .line(let id): proxy.scrollTo(id, anchor: .center)
                        // To the top, so the suggestions under the field stay above the keyboard.
                        case .field(let field): proxy.scrollTo(field, anchor: .top)
                        }
                    }
                    model.scrollTarget = nil
                }
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") { Keyboard.dismiss() }.fontWeight(.semibold).accessibilityIdentifier(
                            "keyboard-done")
                    }
                }
            }
        }
        .background(Palette.background)
        .safeAreaInset(edge: .bottom) {
            if focus == nil { bottomBar }
        }
        // Before the title and toolbar, which belong to the document pane and not to the line panel.
        .inspector(isPresented: regularLineSheet) {
            LineSheet(model: model, laborWord: laborWord)
        }
        .navigationTitle(model.isStored ? model.kind.title(term) : model.kind.newTitle(term))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Delete Draft", systemImage: "trash", role: .destructive) { deleteDraft() }
                } label: {
                    Label("More", systemImage: "ellipsis")
                }
            }
        }
        .sheet(isPresented: compactLineSheet) {
            LineSheet(model: model, laborWord: laborWord)
                .presentationDetents([Self.lineSheetDetent, .large])
                .presentationBackgroundInteraction(.enabled(upThrough: Self.lineSheetDetent))
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: newLineSheet) {
            NewLineSheet(model: model, term: term, laborWord: laborWord)
        }
        .background { BackButtonTitle(title: String(localized: "Edit")) }
        .background {
            ContactPicker(isPresented: $showsContacts) { name, phone, email in
                model.fillCustomer(name: name, phone: phone, email: email)
            }
        }
        .onChange(of: model.content.customerName) { model.customerNameChanged() }
        .onChange(of: model.content.address) { model.addressChanged() }
        .onChange(of: focus) { _, field in
            if field != .address { model.clearAddressSuggestions() }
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
        .onChange(of: profile?.taxSettingsData) {
            if let profile { model.taxSettings = profile.taxSettings }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { Task { await model.leave() } }
        }
        .onDisappear { Task { await model.leave() } }
    }

    /// Preview is the one filled button; Describe the job sits beside it in builds that have it
    /// (VOICE-01). Both are content, not toolbar items, so they stay at the bottom in every pose.
    private var bottomBar: some View {
        HStack(spacing: 10) {
            #if VOICE
                // The voice sheet opens from here once it is built (M7a).
                Button {
                } label: {
                    Label("Describe the Job", systemImage: "mic")
                }
                .buttonStyle(OutlinedButtonStyle())
            #endif
            Button("Preview") { Task { await model.preview() } }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(model.content.lines.isEmpty)
                .opacity(model.content.lines.isEmpty ? 0.4 : 1)
                .accessibilityIdentifier("preview-button")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Palette.background)
        .overlay(alignment: .top) { Divider() }
    }

    private func deleteDraft() {
        Task {
            // A new document that was never saved has nothing to delete (NEW-03).
            if model.isStored { await app.deleteDraft(model.id) } else { app.router.close() }
        }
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

    private var newLineSheet: Binding<Bool> {
        Binding(get: { model.newLineDraft != nil }, set: { if !$0 { model.cancelNewLine() } })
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
    let discard: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(LifecycleWords.versionBanner(original.number, OriginalUntilFinalized(originalState: original.state)))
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
