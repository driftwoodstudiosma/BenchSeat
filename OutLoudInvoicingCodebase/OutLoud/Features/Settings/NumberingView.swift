import OutLoudDomain
import OutLoudPersistence
import SwiftUI

/// Numbering (NUM-03, NUM-04, NUM-06, screens 39 and 39b). A field saves when it is left.
struct NumberingView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile
    @State private var prefix: [DocumentKind: String] = [:]
    @State private var next: [DocumentKind: String] = [:]
    @State private var problem: [DocumentKind: String] = [:]
    @FocusState private var focus: Field?

    private enum Field: Hashable {
        case prefix(DocumentKind), next(DocumentKind)
    }

    var body: some View {
        let term = profile.documentTerm
        Form {
            section(.estimate, title: term.sectionTitle)
            section(.invoice, title: String(localized: "Invoices"))
            Section {
            } footer: {
                Text(
                    "Numbers are given when you finalize, never to drafts. You can start higher, for example to continue from your old system, but not lower than a number you've already used."
                )
            }
        }
        .settingsScreen(String(localized: "Numbering"))
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focus = nil }
            }
        }
        .onAppear { for kind in DocumentKind.allCases { load(kind) } }
        .onChange(of: focus) { old, _ in
            if let old { commit(old) }
        }
        .onDisappear { if let focus { commit(focus) } }
    }

    private func load(_ kind: DocumentKind) {
        prefix[kind] = profile.prefix(for: kind)
        next[kind] = NumberAllocator.padded(profile.nextNumber(for: kind))
    }

    private func display(_ kind: DocumentKind, _ value: Int) -> String {
        DocumentNumber(prefix: profile.prefix(for: kind), value: value).display
    }

    private func section(_ kind: DocumentKind, title: String) -> some View {
        let name =
            kind == .invoice ? String(localized: "invoice") : profile.documentTerm.title.lowercased(with: app.locale)
        return Section {
            LabeledContent("Prefix") {
                TextField("Prefix", text: text($prefix, kind))
                    .multilineTextAlignment(.trailing)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($focus, equals: .prefix(kind))
                    .accessibilityIdentifier("prefix-\(kind.rawValue)")
            }
            LabeledContent("Next Number") {
                TextField("Next Number", text: digits($next, kind))
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .monospacedDigit()
                    .focused($focus, equals: .next(kind))
                    .accessibilityIdentifier("next-\(kind.rawValue)")
            }
        } header: {
            Text(title)
        } footer: {
            if let problem = problem[kind] {
                Text(problem).foregroundStyle(Palette.danger).accessibilityIdentifier(
                    "numbering-problem-\(kind.rawValue)")
            } else {
                Text("Next \(name) will be \(display(kind, profile.nextNumber(for: kind))).")
                    .accessibilityIdentifier("numbering-next-\(kind.rawValue)")
            }
        }
    }

    private func text(_ store: Binding<[DocumentKind: String]>, _ kind: DocumentKind) -> Binding<String> {
        Binding(get: { store.wrappedValue[kind] ?? "" }, set: { store.wrappedValue[kind] = $0 })
    }

    /// Digits only, nine at most, whatever keyboard is attached (NUM-03).
    private func digits(_ store: Binding<[DocumentKind: String]>, _ kind: DocumentKind) -> Binding<String> {
        Binding(
            get: { store.wrappedValue[kind] ?? "" },
            set: { store.wrappedValue[kind] = String($0.filter { $0.isASCII && $0.isNumber }.prefix(9)) })
    }

    private func commit(_ field: Field) {
        switch field {
        case .prefix(let kind): commitPrefix(kind)
        case .next(let kind): commitNext(kind)
        }
    }

    private func commitPrefix(_ kind: DocumentKind) {
        let typed = prefix[kind] ?? ""
        guard PrefixValidator.normalized(typed) != profile.prefix(for: kind) else {
            prefix[kind] = profile.prefix(for: kind)
            return
        }
        Task {
            let issue = await app.setPrefix(typed, for: kind)
            problem[kind] = issue.map { words($0, kind) }
            prefix[kind] = profile.prefix(for: kind)
        }
    }

    private func commitNext(_ kind: DocumentKind) {
        let typed = next[kind] ?? ""
        guard let value = NumberAllocator.parseNextNumber(typed) else {
            // Not a number: the saved one comes back, with no error to dismiss.
            next[kind] = NumberAllocator.padded(profile.nextNumber(for: kind))
            return
        }
        guard value != profile.nextNumber(for: kind) else {
            next[kind] = NumberAllocator.padded(value)
            return
        }
        Task {
            let name =
                kind == .invoice
                ? String(localized: "invoice") : profile.documentTerm.title.lowercased(with: app.locale)
            switch await app.setNextNumber(value, for: kind) {
            case .raisedToLowest(let lowest, let highest):
                // Names the number that is in use, not the one typed, which may never have existed (NUM-03).
                problem[kind] = String(
                    localized:
                        "\(display(kind, highest)) is already used. The next \(name) can't be lower than \(display(kind, lowest))."
                )
            case .saved: problem[kind] = nil
            case nil: break
            }
            next[kind] = NumberAllocator.padded(profile.nextNumber(for: kind))
        }
    }

    private func words(_ issue: PrefixIssue, _ kind: DocumentKind) -> String {
        switch issue {
        case .empty: String(localized: "A prefix needs at least one letter or number.")
        case .tooLong: String(localized: "A prefix can have up to \(PrefixValidator.maxLength) letters and numbers.")
        case .invalidCharacters: String(localized: "A prefix can use letters and numbers only.")
        case .sameAsOtherKind:
            kind == .invoice
                ? String(
                    localized:
                        "Invoices need a different prefix from \(profile.documentTerm.pluralTitle.lowercased(with: app.locale))."
                )
                : String(localized: "\(profile.documentTerm.pluralTitle) need a different prefix from invoices.")
        }
    }
}
