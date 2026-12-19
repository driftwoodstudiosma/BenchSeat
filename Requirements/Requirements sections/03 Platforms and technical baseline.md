## 3. Platforms and technical baseline

#### PLAT-01 · Supported devices

**Priority:** Must

Out Loud Invoicing runs on iPhone, iPad and iPhone Duo from one universal app.

**Acceptance**

- [ ] The app installs and runs on a current iPhone, a current iPad and iPhone Duo.
- [ ] iPhone Duo shows the compact-width layout when folded and the regular-width layout when unfolded, with toolbars where iOS places them (see ADAPT).

#### PLAT-02 · Minimum operating system

**Priority:** Must

The minimum version is iOS and iPadOS 26. The app is always built with the current SDK (iOS 27 or later), because an app built with an earlier SDK does not fill the iPhone Duo displays. Features that need newer systems (for example iPhone Duo APIs in iOS 27) are used only when available.

**Acceptance**

- [ ] The app builds with a deployment target of 26.0 and runs on an iOS 26 device without crashing.
- [ ] Code that uses iOS 27 APIs is guarded by availability checks.
- [ ] The app is built with the iOS 27 SDK or later and fills both iPhone Duo displays.

#### PLAT-03 · Native frameworks only

**Priority:** Must

The app uses Apple frameworks: SwiftUI, SwiftData with CloudKit, PDFKit, Foundation Models, the Speech framework, Natural Language, AVFoundation, MapKit (address suggestions), ContactsUI (the contact picker), PhotosUI and Core Transferable. No third-party SDKs are included. The one bundled file that is not Apple's or the app's own is the open-licensed font used on documents (PDF-01), listed under Acknowledgements in Settings › About.

**Acceptance**

- [ ] The project has no third-party package dependencies.

#### PLAT-04 · New identity

**Priority:** Must

Out Loud Invoicing uses a new bundle identifier and a new iCloud container. Its display name, shown on the Home Screen and in iOS Settings, and its App Store name are both Out Loud Invoicing. The name is never shortened to Out Loud, for trademark reasons; iOS may cut the name off with an ellipsis under the Home Screen icon, which is accepted. Nothing is shared with or imported from Blue Collar Billing or BenchSeat, neither of which shipped.

**Acceptance**

- [ ] The bundle ID and CloudKit container contain no Blue Collar Billing or BenchSeat name.
- [ ] The Home Screen, iOS Settings and Spotlight show the app as Out Loud Invoicing (the Home Screen may shorten it with an ellipsis), no screen, permission prompt, PDF or file name says Out Loud alone, and none says BenchSeat.
- [ ] The app contains no legacy import, Quote handling, PDF-text matching or archive indexing code.

#### PLAT-06 · Price and availability

**Priority:** Must

Out Loud Invoicing 2.0 is free, with no in-app purchases, subscriptions or advertising (monetization is deferred, 27.1). At launch it is offered on the App Store in the United States only. Other countries are added by a later decision; nothing in the app is limited to the United States, and currency, paper size, dates and English voice regions keep working as specified (MONEY-03, PDF-02, L10N-02, VOICE-22).

**Acceptance**

- [ ] The App Store listing shows the app as free with no in-app purchases, available in the United States.

#### PLAT-07 · Asking for an App Store rating

**Priority:** Should

The app may ask for an App Store rating, using Apple's own rating prompt and no screen of its own. It asks when the user returns to Documents after finalizing a document, once they have finalized at least three, and at most once for each version of the app. It never asks in the editor, in Describe the job, in Preview, while sharing, or in a session where an error message was shown. iOS decides whether the prompt appears and limits how often. The app does not learn or store whether the user rated; it keeps only the version it last asked in, on the device.

**Acceptance**

- [ ] With three finalized documents, returning to Documents after a finalize requests the prompt once; a fourth finalize in the same version does not request it again.
- [ ] No request is made from the editor, the Describe the Job sheet, Preview or the share sheet, or after an error in that session.
- [ ] Nothing about the prompt or its result is logged or synced.

#### PLAT-05 · Look and feel

**Priority:** Must

The app uses native iOS 26 components (navigation, toolbars, sheets, lists, search) and adopts the system design language. Custom drawing is limited to the document page, thumbnails and the status line.

**Acceptance**

- [ ] No screen hides the system navigation bar to draw its own header.
- [ ] No bar has a custom background; bars are drawn by iOS (VIS-04).
- [ ] The app supports light and dark appearance on every screen except the document page and PDF, which are always white paper.

---

