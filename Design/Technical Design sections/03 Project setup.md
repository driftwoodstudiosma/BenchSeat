## 3. Project setup

### 3.1 Repository layout

```text
OutLoudInvoicing/                 The repository (github.com/driftwoodstudiosma/OutLoudInvoicing)
  CLAUDE.md  HANDOFF.md  .gitignore
  Requirements/                   Requirements documents
  Design/                         This document, the Styling Guidelines, the test set plan
  Golden Screens/                 The screens to copy
  Go Live Plan/  Monetizations Plan/  Claude outputs/  tools/
  OutLoudInvoicingCodebase/       All code. Nothing outside this folder is built.
    OutLoud.xcodeproj
    Config/                       Identity.xcconfig (bundle ID, team), Variant.xcconfig (15.6),
                                  Shared.xcconfig (project-wide build settings), OutLoud-Info.plist
    Scripts/                      lint.sh, format.sh, ci.sh
    ci_scripts/                   Xcode Cloud hooks (15.1)
    OutLoud/                      App target (Features layer)
      App/                        OutLoudApp, AppModel, Router
      Features/
        DocumentList/  NewDocument/  Editor/  Preview/  IssuedDocument/
        Voice/  Settings/  Profile/  Export/  RecentlyDeleted/
      DesignSystem/               Palette, StatusLine, buttons, typography helpers
      Resources/
        Assets.xcassets           Colors (light/dark), app icon
        Localizable.xcstrings     String Catalog
        PrivacyInfo.xcprivacy
    Packages/
      OutLoudDomain/            Sources/, Tests/
      OutLoudPersistence/       Sources/, Tests/
      OutLoudServices/          Sources/, Tests/
    OutLoudUITests/
```

Agents and Xcode tools are started at the repository root, so `CLAUDE.md` and the documents are in reach; build and test commands name the project inside `OutLoudInvoicingCodebase/`. Code names such as OutLoud.xcodeproj and OutLoudDomain stay (PLAT-04).

### 3.2 Targets and build settings

| Setting | Value | Why |
| --- | --- | --- |
| Deployment target | iOS 26.0 (iPhone and iPad) | PLAT-02; SpeechAnalyzer and Foundation Models need iOS 26 |
| Base SDK | Latest released (iOS 27 or later; Xcode 27.1 at the time of writing) | PLAT-02; an app built with an earlier SDK runs at ordinary iPhone size on iPhone Duo and does not fill its displays |
| Devices | iPhone, iPad (universal) | PLAT-01; iPhone Duo uses the iPhone slice |
| Swift language mode | Swift 6 | ENG-01 |
| Strict concurrency | Complete | ENG-01 |
| Default actor isolation (app target) | MainActor | UI code is main-actor by default; packages stay nonisolated |
| Treat warnings as errors | Yes in Release for the app; in every configuration for the three packages (set in each Package.swift) | Keeps the build at zero warnings |
| Bundle identifier | com.<company>.outloud | PLAT-04; final value set by the owner. Set only in Config/Identity.xcconfig, which holds the placeholder com.example.outloud until then. Likely final value, not yet confirmed (owner, December 13): com.driftwoodstudios.outloudinvoicing |
| Display name (CFBundleDisplayName) | Out Loud Invoicing | PLAT-04; the same as the App Store name. iOS may shorten it with an ellipsis under the icon. No user-facing string uses Out Loud alone; package and target names (OutLoudDomain, OutLoud.xcodeproj) are code names and stay |
| iCloud container | iCloud.com.<company>.outloud | PLAT-04. Not declared in the project until the owner gives the name: a container can never be renamed or deleted, and a signed build with a placeholder would register it. Likely final value, not yet confirmed (owner, December 13): iCloud.com.driftwoodstudios.outloudinvoicing |

### 3.3 Capabilities and Info.plist

| Item | Value |
| --- | --- |
| iCloud | CloudKit, container iCloud.com.<company>.outloud. Added with the entitlements file once the container is named (M9 at the latest); the M0 project has no entitlements |
| Background Modes | Remote notifications (CloudKit pushes for sync); added with the iCloud capability |
| NSMicrophoneUsageDescription | Out Loud Invoicing listens only while you describe a job, to turn what you say into line items. Audio isn't saved or sent anywhere. (VOICE-24; left out of core test builds, section 15.6) |
| NSSpeechRecognitionUsageDescription | Included if the speech framework requires it for the chosen API; text explains on-device recognition. |
| UIApplicationSupportsMultipleScenes | NO in 2.0: one window. The app still resizes and shares the screen with other apps (ADAPT-03); a second window is deferred (Requirements 27.1) |
| ITSAppUsesNonExemptEncryption | NO (the app uses only the system's encryption, so uploads are not asked about export compliance) |
| Supported orientations | All on iPad; portrait and landscape on iPhone. The iPhone Duo inner display does not honor this list, so no layout code reads orientation (ADAPT-05) |

### 3.4 Configurations

- Debug: CloudKit development environment, development APNs, extra logging categories enabled, an in-memory store option for UI tests (launch argument -uiTestingInMemoryStore).
- Release: CloudKit production environment, production APNs, logging at default levels only.
- A launch argument -seedFixtures loads the fixture set used by acceptance scenarios A to J.

---

