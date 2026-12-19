import OutLoudDomain
import OutLoudPersistence
import SwiftData
import SwiftUI

/// The numbering sheet (NUM-07): prefix and Next Number for one document type, checked in memory
/// on every edit and written once, together, on Save. Every rule is `NumberingSheet`'s.
struct NumberingSheetView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [CompanyProfile]
    let kind: DocumentKind

    @State private var rules: NumberingSheet?
    @State private var prefix = ""
    @State private var next = ""
    /// A digit that did not fit; said once and cleared by the next edit.
    @State private var tooManyDigits = false
    @State private var correcting = false
    @State private var askingDiscard = false
    @State private var saving = false
    @FocusState private var focus: Field?

    private enum Field: Hashable {
        case prefix, next
    }

    private var term: DocumentTerm { profiles.first?.documentTerm ?? .estimate }

    var body: some View {
        NavigationStack {
            Group {
                if let rules {
                    form(rules, rules.evaluate(prefixText: prefix, nextText: next))
                } else {
                    Palette.background.ignoresSafeArea()
                }
            }
            .navigationTitle(NumberingWords.title(kind, term))
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            guard rules == nil, let loaded = await app.numberingSheet(for: kind) else { return }
            prefix = loaded.savedPrefix
            next = NumberAllocator.padded(loaded.savedNext)
            rules = loaded
        }
    }

    private func form(_ rules: NumberingSheet, _ result: NumberingSheet.Evaluation) -> some View {
        Form {
            Section {
                preview(result)
            }
            Section {
                LabeledContent("Prefix") {
                    TextField("Prefix", text: $prefix)
                        .multilineTextAlignment(.trailing)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .focused($focus, equals: .prefix)
                        .onSubmit { if result.canSave { save() } }
                        .accessibilityIdentifier("prefix-\(kind.rawValue)")
                }
                LabeledContent("Next Number") {
                    TextField("Next Number", text: $next)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .monospacedDigit()
                        .focused($focus, equals: .next)
                        .onSubmit { if result.canSave { save() } }
                        .accessibilityIdentifier("next-\(kind.rawValue)")
                }
            } footer: {
                footer(result)
            }
        }
        .settingsForm()
        .scrollDismissesKeyboard(.interactively)
        .interactiveDismissDisabled(result.hasChanges)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    if result.hasChanges { askingDiscard = true } else { dismiss() }
                }
                .keyboardShortcut(.cancelAction)
                .accessibilityIdentifier("numbering-cancel")
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
                    .disabled(!result.canSave || saving)
                    .keyboardShortcut(.defaultAction)
                    .accessibilityIdentifier("numbering-save")
            }
        }
        .confirmationDialog("Discard Changes?", isPresented: $askingDiscard, titleVisibility: .visible) {
            Button("Discard Changes", role: .destructive) { dismiss() }
            Button("Keep Editing", role: .cancel) {}
        }
        // Filtered after the field takes the text, which is what makes the field show the filtered
        // text: capitals, letters and digits, six characters (NUM-04); digits only, in any script,
        // up to the limit (NUM-03).
        .onChange(of: prefix) { _, typed in
            let kept = PrefixValidator.typed(typed)
            if kept != typed { prefix = kept }
        }
        .onChange(of: next) { _, typed in
            let kept = NumberAllocator.typedNextNumber(typed, saved: rules.savedNext)
            if kept.text != typed {
                next = kept.text
                tooManyDigits = kept.overflowed
                correcting = true
            } else if correcting {
                // The correction above arrives here as an edit of its own.
                correcting = false
            } else {
                tooManyDigits = false
            }
        }
        .onChange(of: problems(result)) { _, problems in
            // A refusal is heard when it appears, not only seen (NUM-07).
            if let latest = problems.last { AccessibilityNotification.Announcement(latest).post() }
        }
    }

    private func preview(_ result: NumberingSheet.Evaluation) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(NumberingWords.caption(kind, term, unchanged: result.previewIsSaved))
                .font(.subheadline)
                .foregroundStyle(Palette.secondary)
            Text(result.preview.display)
                .font(.largeTitle.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(result.previewIsSaved ? Palette.secondary : Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityIdentifier("numbering-preview-\(kind.rawValue)")
            if let note = result.note {
                Text(NumberingWords.note(note))
                    .font(.footnote)
                    .foregroundStyle(Palette.due)
                    .accessibilityIdentifier("numbering-note-\(kind.rawValue)")
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder private func footer(_ result: NumberingSheet.Evaluation) -> some View {
        let prefixProblem = result.prefixIssue.map {
            NumberingWords.problem(
                $0, kind: kind, term: term, prefix: PrefixValidator.normalized(prefix), locale: app.locale)
        }
        let nextProblem = tooManyDigits ? NumberingWords.tooManyDigits : result.nextIssue.map(NumberingWords.problem)
        if prefixProblem == nil, nextProblem == nil {
            Text("You can change this at any time. Numbers already used are skipped.")
        } else {
            VStack(alignment: .leading, spacing: 8) {
                if let prefixProblem {
                    Text(prefixProblem)
                        .foregroundStyle(Palette.danger)
                        .accessibilityIdentifier("numbering-problem-prefix-\(kind.rawValue)")
                }
                if let nextProblem {
                    Text(nextProblem)
                        .foregroundStyle(Palette.danger)
                        .accessibilityIdentifier("numbering-problem-next-\(kind.rawValue)")
                }
                if !tooManyDigits, case .used(_, let nextFree) = result.nextIssue {
                    Button(NumberingWords.use(nextFree)) { next = NumberAllocator.padded(nextFree) }
                        .font(.body)
                        .accessibilityIdentifier("numbering-use-\(kind.rawValue)")
                }
            }
        }
    }

    private func problems(_ result: NumberingSheet.Evaluation) -> [String] {
        var found: [String] = []
        if let issue = result.prefixIssue {
            found.append(
                NumberingWords.problem(
                    issue, kind: kind, term: term, prefix: PrefixValidator.normalized(prefix), locale: app.locale))
        }
        if tooManyDigits {
            found.append(NumberingWords.tooManyDigits)
        } else if let issue = result.nextIssue {
            found.append(NumberingWords.problem(issue))
        }
        return found
    }

    private func save() {
        guard !saving else { return }
        saving = true
        let term = term
        Task {
            await app.saveNumbering(for: kind, prefixText: prefix, nextText: next) { outcome in
                switch outcome {
                case .saved(let number):
                    dismiss()
                    AccessibilityNotification.Announcement(NumberingWords.saved(kind, term, number)).post()
                case .refused(let fresh):
                    // The store changed underneath, such as a finalize that took the typed number:
                    // the typed values stay and the message names what is true now.
                    rules = fresh
                }
            }
            saving = false
        }
    }
}
