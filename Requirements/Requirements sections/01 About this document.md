## 1. About this document

This document specifies what Out Loud Invoicing 2.0 must do. It replaces the Blue Collar Billing requirements baseline 1.0 and design guide 1.0, which described the unreleased v1 after the fact. This document is written forward, from product decisions made on December 8, 2026, and records the reason for each decision where the reason affects how it should be built.

### 1.1 How to read a requirement

Each requirement has a permanent ID, a short title, a priority, a statement of behavior and acceptance checks. IDs never change once published. A retired requirement keeps its ID and is marked Retired in the change history; a new behavior gets a new ID.

| Priority | Meaning |
| --- | --- |
| Must | Required for the 2.0 release. The release does not ship without it. |
| Should | Expected in 2.0. Can slip to a point release only with an explicit decision. |
| Could | Desirable. Built if time allows, otherwise deferred without a separate decision. |

Acceptance checks are written as observable outcomes a tester can reproduce on a device. Where a requirement depends on a setting, the check states the setting.

### 1.2 Sources

- Blue Collar Billing requirements baseline 1.0 and design guide 1.0 (December 8, 2026), and the v1 source at commit 22fc1ed.
- v1 code review (Claude Doc titled “BenchSeat v1 code review”), including the product decisions recorded there.
- the design canvas: document list, editor (sheet option), voice flow and color directions.

### 1.3 Terms

| Term | Meaning |
| --- | --- |
| Document | An estimate or an invoice. Both share one model and one editor; the type drives labels, numbering and available actions. |
| Draft | A document that has not been finalized. Drafts are editable, have no number and autosave. |
| Finalize | The action that assigns a number, freezes the content and stores the exact PDF. A finalized document is never re-rendered. |
| Line | One charge on a document: description, category, unit, quantity, price and (when tax is on) a taxable flag. |
| Page | The editor view that shows the document laid out like its PDF, with no text fields for lines. |
| Line sheet | The sheet that slides up to edit an existing line with large fields. |
| Charge By | How a line is priced: Hours, Days, Each, Ft, Sq Ft or Flat. The choices offered depend on the category. |
| Job Details | The collapsible group of optional fields under the customer name: job name, address, customer phone, customer email. |
| Version | An editable copy of a finalized document that keeps its number and adds a version label (v2, v3). The first version has no label and is called the Original. |
| Replace with New Version | The menu action that starts a version. It replaces the document only when the version is finalized. Distinct from Duplicate, which makes a separate document with a new number. |
| Void | The final state of a finalized invoice that was cancelled. It is kept, marked Void and excluded from totals. |
| Estimate or Quote | The user's word for documents sent before a job; it names them, their prefix (EST or QUO) and their copy (TERM-01). |
| Company Profile | The business identity printed on documents: name, logo, contact details, ID Numbers (such as a license or tax number) and payment instructions. |
| Transcript | The text produced by talking or typing in the voice flow, before it is turned into lines. |

---

