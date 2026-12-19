## 18. Accessibility

#### A11Y-01 · Dynamic Type

**Priority:** Must

All screens support every text size up to the largest accessibility size. Side-by-side controls stack at accessibility sizes. The document page scales as a whole and can be zoomed.

**Acceptance**

- [ ] At the largest size, the line sheet's fields stack and nothing is clipped.

#### A11Y-02 · VoiceOver

**Priority:** Must

Every control has a label; rows read as type, number, customer, amount and status, and a draft row, which has no share button, is one element; the page reads lines as description, detail, amount and any note; the line sheet announces its label, its status and amount, and the document total after the amount, and says On the estimate once, quietly, when the line first becomes complete; its checkmark is read as Done (LINE-02); when the sheet closes on a new line, VoiceOver says Line 4 added, $170.00 (EDIT-10), and the line reads Just added while tinted; the Job Details row reads Job Details with Collapsed or Expanded (EDIT-04); the editor's top-bar checkmark is read as Done (EDIT-02); Choose from Contacts is read by name. The keyboard bars' helpers are read as sentences: Add a quarter hour, Add half an hour, Add one hour, Add half a day, Add one day, Add a half, Add one, Next field, Add at gmail.com (and each domain the same way), and Add Another Line; each has an identifier so it stays reachable and testable whatever the keyboard bar's place in VoiceOver's order (LINE-02, LINE-03, EDIT-16). The list's title reads as its filter (Invoices, or Unpaid Invoices) and as a button that opens the filter choices (LIST-07). The owed total reads Owed to you, then the amount, and the count line after it (2 unpaid invoices, 1 overdue). The list's Top bubble reads Scroll to top and, while VoiceOver runs, is there whenever the Owed to you header is folded away, after the rows and before the bottom bar (LIST-13). While listening (VOICE-02), VoiceOver does not read live words, which would talk over the user and reach the microphone. Each line added to the tray is announced once at low priority (Line added: oak treads, 6 each, 270 dollars), and when listening stops it announces Listening stopped. 4 lines to check. The outlined Share button reads Share Invoice INV-0042 (or Share Estimate EST-0018). Right after finalizing, VoiceOver starts on the Finalized card and reads it as one element: Finalized as INV-0042. Ready to send to Rosa Kettering. (SEND-09). The letterhead on Company is one button, read as the header's text, with the hint Opens the full page (PROF-07). A page on screen offers the actions Zoom In and Zoom Out and says the new size (SEND-12). Menu items, Print among them, are read by their titles, because iOS reads a menu item by its title; the menu belongs to the document on screen or the row that was pressed. Undo messages are announced (INV-0041 marked unpaid. Undo available; likewise EST-0018 marked open, EST-0018 deleted and Logo removed), and Undo stays reachable as an action while the message shows. While VoiceOver or Switch Control is running the message stays 15 seconds in place of five, and it does not leave while it has accessibility focus (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). An app cannot tell that Voice Control is on, so with Voice Control alone the message keeps its five seconds: a known limit. Questions before an action read their title, then their message, then their buttons. Duplicate reads as its title, then For Rosa Kettering or For a New Customer (NEW-07). In Recently Deleted each row has the actions Restore and Delete Now, double-tap opens its sheet, and a restore is read as EST-0017 restored, with Show (LIFE-08).

**Acceptance**

- [ ] A VoiceOver user can create, finalize and share an invoice without sighted help.
- [ ] With VoiceOver on, describing a job announces each new line once and no live words, then the number of lines to check.
- [ ] Right after finalizing, VoiceOver reads the card first, as one element: Finalized as EST-0019. Ready to send to José Ortega. (SEND-09).

#### A11Y-03 · Targets and contrast

**Priority:** Must

Touch targets are at least 44 by 44 points. Body text and amounts meet 7:1 contrast against their background; all other text meets 4.5:1 (3:1 for large text). Both hold in light and dark mode (Styling Guidelines 2.5). Status is never shown by color alone.

**Acceptance**

- [ ] An accessibility audit in Xcode reports no contrast or target-size issues.
- [ ] With Reduce Transparency on, with Increase Contrast on, and with Liquid Glass set to Tinted in the Settings app, every bar button is readable (VIS-04).

#### A11Y-04 · Reduce Motion

**Priority:** Must

With Reduce Motion on, scroll-to-line, sheet transitions and the listening animation use simple fades or no animation.

**Acceptance**

- [ ] With Reduce Motion on, the listening indicator does not pulse.

---

