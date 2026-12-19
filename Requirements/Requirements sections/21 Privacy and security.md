## 21. Privacy and security

#### PRIV-01 · No data collection

**Priority:** Must

The app has no accounts, no analytics, no advertising and no third-party SDKs. Crash information comes only from Apple's built-in reporting for users who opt in through the system. The App Store privacy label is Data Not Collected.

**Acceptance**

- [ ] Network inspection during normal use shows traffic only to Apple services (iCloud, system speech and model assets, and Apple's address search while an Address field is being typed in, EDIT-05). The recent addresses an empty Address field shows before typing come only from the user's own documents on the device; nothing is sent to Apple for them (EDIT-05).

#### PRIV-02 · Microphone use

**Priority:** Must

The microphone is used only while the listening screen is showing, and audio is never saved (VOICE-71). The permission prompt uses the text in VOICE-24.

**Acceptance**

- [ ] The recording indicator appears only while listening.

#### PRIV-03 · On-device processing

**Priority:** Must

Speech recognition and line making run on the device, and in the App Store app no audio and no words are sent anywhere (VOICE-70). The words of a description and its staged lines are kept only in a file on the device they were said on: never in the synced document, never in iCloud and never in device backups. They are removed once the lines are added and the Undo message has gone (VOICE-19), when the user discards them, when the draft is deleted or finalized, and after 7 days at most (VOICE-72). The words and line text never appear in logs or crash reports (VOICE-73).

**Acceptance**

- [ ] With lines staged on an iPhone, the same draft on an iPad shows no words and no staged lines.
- [ ] Once the Undo message has gone, no copy of the words remains on the device.

#### PRIV-04 · Privacy manifest

**Priority:** Must

The app includes an accurate privacy manifest listing required-reason APIs.

**Acceptance**

- [ ] App Store submission validation reports no privacy manifest issues.

#### PRIV-05 · App lock

**Priority:** Must

The app has no lock of its own in 2.0. iOS already lets any app require Face ID from its Home Screen icon. Settings says nothing about it: the footer under About that pointed to Require Face ID is removed (owner, December 16).

**Acceptance**

- [ ] Settings › About has no footer about Require Face ID.
- [ ] With Require Face ID set in iOS, the app opens only after Face ID.

---

