import OutLoudDomain
import OutLoudPersistence
import OutLoudServices
import SwiftUI

/// Template (PDF-01, screen 35b): each template as a miniature page of the same document.
struct TemplatePickerView: View {
    @Environment(AppModel.self) private var app
    let profile: CompanyProfile
    @State private var pages: [String: Image] = [:]

    var body: some View {
        let term = profile.documentTerm
        Form {
            Section {
                ForEach(TemplateSpec.all, id: \.id) { template in
                    NavigationLink(value: SettingsRoute.templatePreview(template.id)) {
                        HStack(spacing: 14) {
                            DocumentThumbnailView(image: pages[template.id], isDraft: false)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(SettingsWords.templateName(template.id))
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(Palette.ink)
                                Text(SettingsWords.templateDetail(template.id, term: term))
                                    .font(.footnote)
                                    .foregroundStyle(Palette.secondary)
                            }
                            Spacer(minLength: 0)
                            if profile.templateID == template.id {
                                Image(systemName: "checkmark")
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Palette.accent)
                                    .accessibilityHidden(true)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .accessibilityAddTraits(profile.templateID == template.id ? .isSelected : [])
                    .accessibilityIdentifier("template-\(template.id)")
                }
            } header: {
                Text(
                    "Used for every new \(term.title.lowercased(with: app.locale)) and invoice. Finished documents keep the template they were made with."
                )
                .textCase(nil)
                .font(.footnote)
            } footer: {
                Text("Tap a page to see it full size.")
            }
        }
        .settingsScreen(String(localized: "Template"))
        .task(id: "\(profile.paperSizeRaw)|\(app.settingsStamp)") {
            let sample = SampleJob(term: term, currency: profile.currency, calendar: app.calendar)
            for template in TemplateSpec.all {
                let source = await app.templateSource(template.id, paper: profile.paperSize, sample: sample)
                let data = await Task.detached { DocumentRenderer().thumbnail(source, isDraft: false) }.value
                if let image = data.flatMap(UIImage.init(data:)) { pages[template.id] = Image(uiImage: image) }
            }
        }
    }
}

/// One template at full size (PDF-01, screen 35c). Nothing changes until Use is tapped.
struct TemplatePreviewView: View {
    @Environment(AppModel.self) private var app
    let templateID: String
    let profile: CompanyProfile
    @State private var pdf: Data?

    var body: some View {
        let name = SettingsWords.templateName(templateID)
        VStack(spacing: 0) {
            Text("Pinch to zoom")
                .font(.footnote)
                .foregroundStyle(Palette.secondary)
                .padding(.top, 8)
            if let pdf {
                PDFPageView(data: pdf).accessibilityIdentifier("template-page")
            } else {
                Spacer()
            }
        }
        .background(Palette.background)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                Text(SettingsWords.templateDetail(templateID, term: profile.documentTerm))
                    .font(.footnote)
                    .foregroundStyle(Palette.secondary)
                    .multilineTextAlignment(.center)
                Button(String(localized: "Use \(name)")) {
                    app.router.settingsPath.removeLast()
                    if profile.templateID != templateID { Task { await app.update(.template(templateID)) } }
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("template-use")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(Palette.background)
        }
        .navigationTitle(name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            let sample = SampleJob(term: profile.documentTerm, currency: profile.currency, calendar: app.calendar)
            let source = await app.templateSource(templateID, paper: profile.paperSize, sample: sample)
            pdf = await Task.detached { DocumentRenderer().pdf(source) }.value
        }
    }
}
