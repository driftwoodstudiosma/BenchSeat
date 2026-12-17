import Foundation
import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import UIKit

/// Settings and the company profile (Requirements sections 13 and 14). Each call is one
/// committed change and one save (SET-01).
extension AppModel {
    func update(_ change: ProfileChange) async {
        await attempt { [self] store in
            try await store.updateProfile(change, now: now, profileDefaults: profileDefaults)
            settingsChanged()
        }
    }

    /// nil when the prefix was saved; otherwise why it was refused (NUM-04).
    func setPrefix(_ text: String, for kind: DocumentKind) async -> PrefixIssue? {
        var issue: PrefixIssue?
        await attempt { [self] store in
            issue = try await store.setPrefix(text, for: kind, now: now, profileDefaults: profileDefaults)
        }
        return issue
    }

    func setNextNumber(_ value: Int, for kind: DocumentKind) async -> NextNumberOutcome? {
        var outcome: NextNumberOutcome?
        await attempt { [self] store in
            outcome = try await store.setNextNumber(value, for: kind, now: now, profileDefaults: profileDefaults)
        }
        return outcome
    }

    func estimateCounts() async -> EstimateCounts? {
        guard let store else { return nil }
        return try? await store.estimateCounts()
    }

    // MARK: Template (PDF-01)

    /// The page the Template screens draw, in one template: the latest finished invoice, else
    /// the latest finished estimate, else the sample job, always laid out afresh on the
    /// paper size in Settings. A stored PDF is never shown here.
    func templateSource(_ templateID: String, paper: PaperSize, sample: SampleJob) async -> RenderSource {
        await latestFinished(templateID, paper: paper)
            ?? sample.renderSource(templateID: templateID, paper: paper, locale: locale, calendar: calendar)
    }

    /// nil when nothing has been finalized, which means the sample job.
    private func latestFinished(_ templateID: String, paper: PaperSize) async -> RenderSource? {
        guard let store, let id = try? await store.templatePreviewSource() else { return nil }
        let (now, calendar, locale) = (now, calendar, locale)
        return try? await store.read(id, profileDefaults: profileDefaults) { document, profile in
            var source = RenderSource(
                document: document, profile: profile, provisional: false, now: now, calendar: calendar, locale: locale)
            source.template = .named(templateID)
            source.input.paper = paper
            return source
        }
    }

    // MARK: Preview from Company (PROF-07)

    /// The full page Company opens: the Template screens' document with the business details as they
    /// are now. A fresh drawing; the stored PDF is never read or changed.
    func companyPreview(_ details: CompanyDetails, term: DocumentTerm, currency: CurrencyCode) async
        -> CompanyPreview
    {
        if let latest = await latestFinished(details.templateID, paper: details.paper) {
            return CompanyPreview(source: details.applied(to: latest), isSample: false)
        }
        return CompanyPreview(
            source: details.applied(to: sampleInvoice(details, term: term, currency: currency)), isSample: true)
    }

    /// The header alone, for the top of Company. It reads no document: the company block does not
    /// depend on which one is under it.
    func letterhead(_ details: CompanyDetails) async -> Letterhead {
        let source = details.applied(to: sampleInvoice(details, term: .estimate, currency: .usd))
        return await Task.detached { DocumentRenderer().letterhead(source) }.value
    }

    private func sampleInvoice(_ details: CompanyDetails, term: DocumentTerm, currency: CurrencyCode)
        -> RenderSource
    {
        SampleJob(kind: .invoice, term: term, currency: currency, calendar: calendar)
            .renderSource(templateID: details.templateID, paper: details.paper, locale: locale, calendar: calendar)
    }

    // MARK: Logo (PROF-04, ERR-04)

    /// Reads a chosen file off the main thread. nil when it is not an image the app can use.
    nonisolated func loadLogo(_ data: Data) async -> CGImage? {
        try? LogoProcessor.load(data)
    }

    func saveLogo(_ image: CGImage, shape: LogoShape, placement: LogoPlacement) async -> Bool {
        let data = await Task.detached { LogoProcessor.cropped(image, shape: shape, placement: placement) }.value
        guard let data else { return false }
        await update(.logo(data, isWide: shape == .wide))
        return true
    }

    /// Remove Logo, with Undo (PROF-05). The removed bytes live only in the toast's closure, so
    /// no second copy is written and they go when the toast does.
    func removeLogo() async {
        guard let store else { return }
        let previous = try? await store.logo(profileDefaults: profileDefaults)
        await attempt { [self] store in
            try await store.updateProfile(.logo(nil, isWide: false), now: now, profileDefaults: profileDefaults)
            settingsChanged()
            guard let previous = previous ?? nil else { return }
            toast = Toast(message: String(localized: "Logo removed")) { [self] in
                await update(.logo(previous.data, isWide: previous.isWide))
            }
        }
    }

    // MARK: About (SET-04)

    /// Writes the diagnostics text and opens the share sheet with it. Nothing is sent unless the user sends it.
    func shareDiagnostics() async {
        guard let store else { return }
        let counts = (try? await store.countsByState()) ?? [:]
        let info = Bundle.main.infoDictionary
        let (model, system) = (
            UIDevice.current.model, "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"
        )
        let date = Date()
        let url = await Task.detached { () -> URL? in
            let report = DiagnosticsReport(
                appVersion: info?["CFBundleShortVersionString"] as? String ?? "",
                build: info?["CFBundleVersion"] as? String ?? "", system: system, deviceModel: model,
                // iCloud arrives with M9; until then every copy is on the device only.
                storage: "Only on this device", counts: counts,
                logLines: DiagnosticsReport.recentLogLines(subsystem: "OutLoudInvoicing"), date: date)
            return try? SharePreparer.write(Data(report.text.utf8), named: "Out Loud Invoicing diagnostics.txt")
        }.value
        if let url { shareItem = ShareItem(documentID: nil, url: url) }
    }

    /// 2.0.0 (1), with the kind of test build after it (VOICE-87).
    var versionLabel: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? ""
        let build = info?["CFBundleVersion"] as? String ?? ""
        let base = "\(SettingsWords.shortVersion(version)) (\(build))"
        #if TESTER_TOOLS
            return "\(base) · Full test"
        #elseif VOICE
            return base
        #else
            return "\(base) · Core test"
        #endif
    }
}

/// What Company puts on a page, as plain values, so its previews redraw only when one of them changes.
nonisolated struct CompanyDetails: Equatable, Sendable {
    var company: CompanySnapshot
    var logo: LogoImage?
    var templateID: String
    var paper: PaperSize

    func applied(to source: RenderSource) -> RenderSource {
        var source = source
        // The word for labor is not on Company; a finished document keeps its own (TERM-14).
        let laborWord = source.input.company.laborWord
        source.input.company = company
        source.input.company.laborWord = laborWord
        source.input.logo = logo
        return source
    }
}

extension CompanyDetails {
    init(_ profile: CompanyProfile) {
        self.init(
            company: profile.snapshot,
            logo: profile.logoData.map { LogoImage(data: $0, isWide: profile.logoShapeRaw == "wide") },
            templateID: profile.templateID, paper: profile.paperSize)
    }
}

struct CompanyPreview {
    var source: RenderSource
    var isSample: Bool
}
