## 17. Language and regions

#### L10N-01 · Ready for translation

**Priority:** Must

Every user-facing string, including PDF labels, error messages and plurals, is in a String Catalog. No user-facing text is assembled by joining fragments in code.

**Acceptance**

- [ ] Exporting the catalog lists every visible string in the app.

#### L10N-02 · Locale-aware formatting

**Priority:** Must

Numbers, currency and dates are formatted and parsed using the device locale. Dates are always written in the Gregorian calendar, whatever calendar the device is set to (DATE-06).

**Acceptance**

- [ ] With region Mexico, totals show MXN formatting and dates use day-month order.

#### L10N-03 · Layout tolerance

**Priority:** Must

Layouts accommodate text 40% longer than English without truncating labels or buttons.

Right-to-left languages, such as Arabic and Hebrew, are not supported in 2.0. Views use leading and trailing alignment rather than left and right, so mirrored layouts can be added later. PDF templates are left to right.

**Acceptance**

- [ ] A pseudo-localized build with 40% longer strings shows no clipped controls.

#### L10N-04 · Spanish release

**Priority:** Could

Spanish (Mexico and Latin America) is released after 2.0 is stable. It includes translated UI and PDF labels, the basic reader's Spanish number forms, trade words and trained model, and Spanish speech recognition.

**Acceptance**

- [ ] Planned for a later release; 2.0 must not block it.

---

