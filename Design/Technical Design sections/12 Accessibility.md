## 12. Accessibility

- Every interactive element has an accessibilityLabel; rows combine children into one element with label "Invoice INV-0042, Rosa Kettering, $820.00, Unpaid, 4 days" and custom actions for Mark Paid (or Mark Unpaid) and Share (A11Y-02).
- DocumentPageView exposes each line region as an accessibility element ("Line 2, Lumber, Materials, flat rate, $500.00") with an activate action that opens the sheet.
- Dynamic Type: all text uses text styles; layouts switch from HStack to VStack with ViewThatFits or dynamicTypeSize checks at accessibility sizes (A11Y-01). The editor page uses text styles like the rest of the app; a PDF on screen scales as one piece and supports zoom.
- Reduce Motion: scroll-to-line and sheet transitions use .animation(nil) or fades; the listening indicator is static (A11Y-04).
- Contrast: a unit test computes WCAG contrast from the asset catalog values and checks 7:1 for primary text and amounts (ink on background and on card) and 4.5:1 for every other text pair in section 10.1 (A11Y-03, Styling Guidelines 2.5).
- Xcode accessibility audits (performAccessibilityAudit in UI tests) run on each main screen.
- The Undo message (`ToastHost`) stays 5 seconds. While VoiceOver or Switch Control is running it stays 15, and it does not leave while it has accessibility focus (`@AccessibilityFocusState`). Reduce Motion behavior is unchanged. iOS gives an app no way to tell that Voice Control is on, so with it alone the message keeps 5 seconds: a known limit (A11Y-02; December 18).

---

