# BenchSeat Styling Guidelines

_How BenchSeat looks, feels and reads_

- **Document version:** 0.4 (working draft)
- **Date:** December 8, 2026
- **Status:** Sections 2 to 9 and 11 are in force; sections marked TO DO are still to be designed.
- **Source of truth:** This Markdown file. The .docx next to it is a review copy.
- **Change history:** 0.3: Coastal Deep palette. 0.4: adopted parts of an external Chambray Coastal guide — chambray rule, voice table, quiet status text, typography, motion, empty states, sample job, PDF specification, rule-by-rule rationale.

## Contents

- [1. About these guidelines](#1-about-these-guidelines)
- [2. Principles](#2-principles)
- [3. Voice and tone](#3-voice-and-tone)
- [4. Layout, spacing and native components](#4-layout-spacing-and-native-components)
- [5. Color](#5-color)
- [6. Typography and icons](#6-typography-and-icons)
- [7. Status display](#7-status-display)
- [8. Motion](#8-motion)
- [9. Empty states and sample data](#9-empty-states-and-sample-data)
- [10. PDF documents](#10-pdf-documents)
- [11. Never do](#11-never-do)
- [12. Brand identity](#12-brand-identity)
- [13. Sources and decisions](#13-sources-and-decisions)

---

## 1. About these guidelines

These guidelines describe how BenchSeat looks, feels and reads. The requirements say what the app does; the technical design says how it is built; this document says how it should come across to a tradesperson holding a phone in a truck, and to the customer reading the estimate at their kitchen table.

They are written for two audiences: people designing and reviewing screens, and AI coding agents building them. Section 11 lists each rule with the reason for it and how strictly to apply it. Rules marked Hard are never broken; rules marked Default apply unless a person decides otherwise for a specific screen.

> **Note:** Status: working draft. Sections 2 to 9 and 11 are in force. Sections marked TO DO are still to be designed. Version 0.4 merges the adopted parts of an external Chambray Coastal style guide reviewed on December 8, 2026 (see section 13).

---

## 2. Principles

- Native first. Search, sharing, text fields, menus and navigation behave exactly as an iPhone user expects. Spend design effort on what a contractor looks at all day: documents, line items and totals.
- The document is the product. Customer names, job details, work descriptions and amounts get the best space on every screen and every page.
- One distinctive idea: the chambray rule. A thin chambray-blue line sits above the totals on finished documents. It appears on the PDF, in the in-app preview and in document thumbnails, and nowhere else. It gives BenchSeat paperwork a recognizable detail.
- Quiet by default. Color, weight and motion are spent only where they carry meaning: an action, a total, a status that needs attention.
- Plainspoken. The app talks the way someone would explain the job to a customer, not like a marketing page.

---

## 3. Voice and tone

Use the words of the trade: job, labor, materials, amount due, estimate, invoice. Name the action on the button. When something goes wrong, say what happened and what the person can do next, in one or two short sentences. Use sentence case for titles and actions.

| Moment | Use | Avoid |
| --- | --- | --- |
| Start a document | New estimate · New invoice | Create a new project document |
| Introduce voice entry | Describe the job. Hint: "For example, 6 hours at $85 an hour, plus $240 for lumber." | Tell us about your project and let AI do the heavy lifting. |
| Review the transcript | Check what you said · Turn into lines | Review your AI-generated results |
| Use an existing estimate | Start invoice from estimate | Convert your workflow in one tap |
| Remove a line | Remove line item | Are you sure you want to proceed? |
| Record a payment | Mark paid | Celebrate getting paid! |
| Cancel an invoice | Void invoice. "INV-0042 stays in your records, marked Void, and won't count as owed." | This action cannot be undone. Proceed? |
| PDF creation fails | "Couldn't create the PDF. Your invoice is saved. Try again." | Oops! Something went wrong. |
| Voice not available | "Voice isn't available on this iPhone. You can type the job instead." | Unsupported device detected. |

### 3.1 Word list

| Prefer | Instead of |
| --- | --- |
| Job | Project, engagement |
| Line item | Entry, row, record |
| Labor, Materials, Other | Services, goods, miscellaneous |
| Amount due, Estimate total | Grand total, balance (on estimates) |
| Owed | Outstanding receivables |
| Remove, Delete (drafts and estimates), Void (invoices) | Trash, destroy, discard |
| Describe the job | AI assistant, smart entry, magic |

Never use: effortless, seamless, made easy, supercharge, magic, smart, AI-powered, exclamation points, "Let's get started", "Oops".

> **Note:** Logged idea, not yet a feature: when voice entry is ambiguous, ask a plain question during review, for example "Is $500 the total for all 35 boards?"

---

## 4. Layout, spacing and native components

Every screen has a clear title, one primary action and a consistent place for amounts.

| Use native iOS for | Design for this app |
| --- | --- |
| Navigation bar and large title, search field, the All / Estimates / Invoices / Drafts segmented control | Document rows with a PDF thumbnail, customer or job name, metadata and a right-aligned amount with status under it |
| Keyboard, text fields, date pickers, menus, share sheet | The document page in the editor, and the line sheet |
| Confirmation dialogs and destructive actions | The running total, the preview and the printed PDF |
| List editing and reordering conventions | Entry points for new documents (the New sheet) |

### 4.1 Spacing

- Starting values for custom layouts: 20 pt side margins, 8 pt between related lines of text, 24 pt between sections. Native components keep their system spacing.
- Thin dividers between document rows; spacing, not boxes, groups fields inside the editor and sheets.
- Rows grow with Dynamic Type. A two-line job name is fine; let the row grow before shrinking type.
- No card inside a card. Use a divider or a change in spacing.
- No eyebrow label above a screen title. Documents is enough. An upper label is allowed only when it adds real context, such as INVOICE · INV-0042 above a customer name.

### 4.2 Document row

- Left: the page thumbnail (with its paper shadow).
- Middle: type and number in secondary text, customer or job name in headline weight, job or address in secondary text.
- Right: the amount, right-aligned with tabular figures, and the status line under it (section 7).
- Trailing: the share button (square.and.arrow.up), 44 by 44 pt.

### 4.3 Editor line

On the page, a line reads like the PDF: Pressure-treated treads, then Materials · 4 ea × $62.50 underneath, with $250.00 aligned right. Opening it shows the line sheet with description, category, unit, quantity and price. Choosing the Flat unit leaves one amount field. The description and amount stay in the same places in every mode. While a line is open, it gets a pale accent-tint inset on the page so you can see which one you are editing.

> **Note:** TO DO: Sheet anatomy, iPad and iPhone Duo layouts, density checks at the largest text sizes.

---

## 5. Color

Palette: Coastal Deep, the navy-forward variant of Chambray Coastal (chosen December 8, 2026). Most of every screen is ink, white and blue-gray. Blue guides the eye to a control or a document total.

| Role | Light | Dark | Used for |
| --- | --- | --- | --- |
| Ink | #0B2033 | #E6EDF3 | Titles, document names, amounts, body text, the Owed total |
| Action blue | #1B5D8C | #6FB2E3 | Primary buttons, text links, actionable toolbar and share icons, the open-line outline |
| Blue tint | #E0EAF3 | #16324A | Brief emphasis for a new or voice-added line, the open line inset, the PDF total band |
| Background | #EEF2F6 | #08111A | Behind lists, grouped forms and the document page |
| Surface | #FFFFFF | #111D28 | Document rows, forms, sheets |
| Separator | #DEE5EC | #202E3A | Hairlines between rows and sections |
| Secondary text | #4A5866 | #98A7B4 | Labels, dates, document type and number, status details |
| Paid | #1E6B47 | #7CC9A0 | The words Paid and Accepted |
| Unpaid | #7A5410 | #E3B964 | The words Unpaid and Expired |
| Overdue | #93391C | #F0A08A | The word Overdue only |
| Destructive | #B42318 | #F59A8F | Remove, Delete, Void actions and validation errors |
| Selected filter | White on #DDE5ED, ink text | #6FB2E3 with #08111A text | The selected segment of the Documents filter |
| Emphasis fills | Paid #DCEFE4, Unpaid #F5ECD6, Overdue #F6E2DA | Paid #173A2A, Unpaid #3A2D12, Overdue #3F1E15 | Only where the status is the task, for example the Overdue banner on an invoice detail screen |

### 5.1 Where blue is allowed

- Solid blue on the one primary action of a screen.
- Blue text or icons on quiet interactive controls.
- The chambray rule on finished documents.
- Headers, ordinary dividers, document amounts and row backgrounds stay neutral.
- Green, ochre and rust are reserved for status. Document types never get their own accent colors.
- Status color always comes with a word; color alone never carries meaning.

> **Note:** TO DO: Verify every pair at 4.5:1 in the app, and have the identity designer confirm the final values.

---

## 6. Typography and icons

SF Pro through Dynamic Type text styles only, so everything scales with the user's text size. The app feels sharp because names and numbers line up.

| Element | Text style | Notes |
| --- | --- | --- |
| Screen titles (Documents) | Large Title | System navigation bar large title |
| Section headings | Title 3, semibold |  |
| Document and customer names | Headline | Up to two lines in rows |
| Supporting text, metadata, status details | Subheadline or Footnote | Secondary text color |
| Amounts in lists | Headline, tabular figures | Right-aligned so $820.00 and $1,265.50 line up |
| Amount due on a detail screen | Title 2, bold, tabular figures | The strongest type on the screen |

### 6.1 Icons

- SF Symbols only: square.and.arrow.up for Share, magnifyingglass for Search, plus for New, mic for Describe the job.
- Icon-only controls have an accessibility label and at least a 44 by 44 pt hit area.
- Unfamiliar actions use text labels, for example Start invoice from estimate. Never an unlabeled symbol.
- No decorative icon beside every field.

---

## 7. Status display

Status sits on a short line under the amount. Only the status word takes color; the date or age stays in secondary text. One status per row, with room around it. No capsule, dot or outlined badge in lists.

| Display | Treatment |
| --- | --- |
| Unpaid · Due Dec 18 | Ochre for Unpaid; the due date tells the contractor when to follow up |
| Overdue · 17 days | Rust for Overdue, the days past due in secondary text |
| Paid · Dec 1 | Muted green for Paid |
| Draft · Edited today | Secondary ink for the whole line |
| Open · Valid until Dec 31 | Secondary ink for an estimate awaiting an answer |
| Expired · Dec 31 | Ochre for Expired |
| Accepted · Dec 7 | Muted green, estimates |
| Declined · Dec 7 | Secondary ink, estimates |
| Void · Dec 7 | Secondary ink; on the detail screen the amount stays legible and is struck through |

Example: the row for Morgan Ruiz shows $820.00 at the upper right in headline weight and Unpaid · Due Dec 18 below it. Where collecting payment is the task (an overdue invoice's detail screen), Overdue may get an emphasis fill from section 5.

---

## 8. Motion

Standard iOS navigation, sheet and keyboard transitions. For custom behavior, move only what the user just acted on.

- Adding a line reveals it in place. The total updates directly, never counting up.
- Reordering follows the finger and settles once when released.
- Changing the Documents filter swaps the rows; the header and filter stay still. The list never slides.
- A voice-added line keeps a pale blue background until the user reviews it.
- While listening, a small live waveform shows the microphone level. No pulsing orb.
- A checkmark confirms that a PDF was saved. No confetti.
- With Reduce Motion on, custom state changes appear immediately.

---

## 9. Empty states and sample data

An empty state explains the current view in one line and offers the next action when there is one. It sits where the content would appear, without illustrations.

| Situation | Title and text | Actions |
| --- | --- | --- |
| First launch | No documents yet · "Start with an estimate, or create an invoice for work you've already done." | New estimate, New invoice, View sample estimate |
| No drafts | No drafts · "Estimates and invoices you start but don't finish appear here." | None |
| Search finds nothing | No documents match "Parker deck" · "Try the customer's name or street address." | None |
| New document, no lines | No line items yet | Add line item, Describe the job |

### 9.1 The sample job

Every screenshot, preview, demo and test fixture uses one coherent job, and the figures match in the editor, the list and the PDF:

| Line | Category and unit | Qty × price | Amount |
| --- | --- | --- | --- |
| Remove and rebuild lower stair treads | Labor, hours | 6 × $85.00 | $510.00 |
| Pressure-treated treads | Materials, each | 4 × $62.50 | $250.00 |
| Exterior screws and hardware | Materials, flat | Flat rate | $60.00 |
| Total |  |  | $820.00 |

Business: Cedar Line Carpentry, 212 Mill St, Westbrook. Customer: Morgan Ruiz. Job: Back stair repair. Sample documents open from View sample estimate and never appear in the user's own document list.

---

## 10. PDF documents

A finished document should look as considered on the customer's kitchen table as on the contractor's phone, and hold up on a black-and-white office printer.

- Page: US Letter by default (A4 where customary), white, navy ink, margins of about half an inch.
- Header: company name and contact details on the left; Estimate or Invoice, the number and the dates on the right. The logo gets a small, fixed area; with no logo, the company name carries the header.
- Customer and job: name, job name and site address in their own compact block. If more than one address appears, each is labeled.
- Work and prices: the description gets the widest column. Short scope text that wraps cleanly when longer.
- Totals: the chambray rule (a thin action-blue line) sits above the summary. Subtotal and tax, when used, align with the price column. A pale blue band holds Estimate total or Amount due and the figure. Everything reads clearly in grayscale.
- After the totals: payment instructions (invoices) and notes, when present.
- Continuation: table headings repeat on later pages; individual line items stay together; the totals block stays intact if it moves to the next page.
- Hard rule: branding never pushes the customer, the work or the amount off page one of a short document.

### 10.1 Templates

| Template | Line table | Character |
| --- | --- | --- |
| Classic | Description, Qty, Rate, Amount columns; units shown with quantities; a flat item shows Flat rate under Rate | Traditional invoice layout, familiar to customers and bookkeepers |
| Compact | Description and Amount, with a detail line under each description (Materials · 4 ea × $62.50) | The same reading pattern as the editor page; fits more on one page |
| Modern | To be designed | To be designed |

> **Note:** TO DO: Full specifications for each template: grid, type scale, header arrangements, footer.

---

## 11. Never do

These rules keep BenchSeat from looking machine-made and keep the work in front of the user. Hard means never broken. Default means it applies unless a person decides otherwise for a specific screen. Home, onboarding and App Store screenshots have more room for brand expression than the document list and editor.

| Rule | Why it exists | Strictness |
| --- | --- | --- |
| No gradients, glowing borders, glass panels or layered shadows on custom controls | A solid blue primary button is easy to find on a calm screen. If every surface has its own effect, the screen loses its focal point. Gradients are the clearest sign of a generated app. | Default. Native iOS materials follow system conventions; designer-made identity work is exempt. |
| No cream or beige backgrounds with serif headlines and clay accents | That combination is a recognizable AI default look and does not fit the palette. | Hard in the app. Serif type is allowed in PDF templates. |
| Never hide the navigation bar or replace it with a custom header | Custom headers lose the back gesture, collapsing titles, accessibility and iPad behavior. | Hard |
| No hero banners, slogans, stock photos, illustrations or motivational lines on working screens | On the document list and editor they push documents and prices down the screen. | Hard for the document list and editor. Onboarding and App Store screenshots may use photography. |
| No eyebrow labels above screen titles | A label like YOUR WORKSPACE takes a line and tells the user nothing. | Default. Allowed when it adds real context, such as a document number above a name. |
| No card inside a card; no stacks of cards as the default container | Nested cards add padding around every row, so less of the estimate fits on screen. | Default. Cards only for physical objects such as document thumbnails; the open line may get a tinted inset. |
| Shadows only on things that represent paper | A shadow on a thumbnail says "this is a document". Shadows on rows and buttons are noise. | Default |
| No decorative colored stripes or left-border accents | They decorate rather than inform, and are a common generated-UI tell. | Default. Allowed when the color encodes data. |
| No pill for every status, and no accent color per document type | The eye should land on the customer and the amount first; colored capsules compete with them. | Default. Overdue may get an emphasis fill where collecting payment is the task. |
| No sparkles, orbs or hype words for voice entry | "Describe the job" tells a contractor what to do; "let AI work its magic" leaves them guessing. | Hard. A mic icon and a small live waveform are useful feedback. |
| No emoji as icons; no decorative icon beside every field; no unlabeled icons for unfamiliar actions | Emoji render inconsistently and are read aloud by VoiceOver. A symbol for Start invoice from estimate makes the user guess. | Default. Familiar symbols (share, search, plus, mic) are fine. |
| No animated totals, bouncing buttons, confetti, idle pulsing or sliding lists | When someone changes 6 hours to 7, they want to check the new total immediately. | Default. Motion that explains a change is kept (section 8). |
| No color literals in views | Dark mode, consistency and a future palette change all depend on one source of colors. | Hard. PDF template colors live in the template definitions. |
| No marketing words or exclamation points in interface copy | Tradespeople distrust hype; plain words read as competent. | Hard in the app. App Store copy may be warmer. |
| No placeholder names or prices in screenshots and demos | A coherent job with totals that add up shows how the app really works; John Doe and arbitrary amounts waste the example. | Hard for public screenshots and demos. Developers may use placeholders while testing. |
| No settings switches that hide unfinished features | v1 hid voice behind a beta switch, so most users would never have found it. | Hard. Use build flags. Real preferences (tax, iCloud) are fine. |
| Branding never pushes the job or amount off page one of a short PDF | The customer wants to see whose estimate it is, what they are paying for and how much. | Hard |

---

## 12. Brand identity

Inputs for the identity designer: the Coastal Deep palette, the chambray rule as the recurring detail, and the principle that the document is the product.

> **Note:** TO DO: Brief for a human designer: wordmark, logo mark and app icon (light, dark and tinted), onboarding and App Store imagery.

---

## 13. Sources and decisions

- BenchSeat Requirements v2 (Requirements/), especially PLAT-05, LIST-04, VOICE-01, PDF-09, PDF-10, SAMPLE-01 and VIS-01 to VIS-03.
- BenchSeat Technical Design v2 (Design/), section 10 Design system implementation.
- Apple Human Interface Guidelines for iOS and iPadOS.
- External Chambray Coastal style guide, reviewed December 8, 2026. Adopted: the chambray rule, voice and tone table, "Describe the job", quiet status text, amount alignment, motion rules, empty states, the sample job, the PDF specification and the rule-by-rule rationale. Adjusted: fixed point sizes became text styles; Qty, Rate and Amount columns became the Classic template. Rejected: a photograph on Home, a missing-details warning at Preview, a Save draft button, a tab bar and E-1042 style numbers.
