## 10. Design system implementation

### 10.1 Colors

All colors live in Assets.xcassets as named color sets with Any and Dark appearances, exposed through a Palette enum. Views never use color literals (VIS-01).

| Token | Light | Dark (proposed) | Use |
| --- | --- | --- | --- |
| ink | #0B2033 | #E6EDF3 | Primary text, Done buttons, voice button background, Owed to you total |
| accent | #1B5D8C | #6FB2E3 | Tint, New button, links, open-line outline |
| tint | #E0EAF3 | #16324A | New and voice-added line tint |
| background | #EEF2F6 | #08111A | List and page background |
| card | #FFFFFF | #111D28 | Rows and grouped content |
| separator | #DEE5EC | #1F2D3B | Hairlines |
| secondary | #4A5866 | #9BAAB8 | Secondary text |
| paid | #1E6B47 (fill #DCEFE4) | #6FCB98 (fill #173A2A) | The words Paid and Accepted; fill only for emphasis |
| due | #7A5410 (fill #F5ECD6) | #E0B062 (fill #3A2D12) | The words Unpaid and Expired |
| overdue | #93391C (fill #F7E8E2) | #EF8B6B (fill #3F1E15) | The word Overdue; fill on payment-focused detail screens |
| danger | #B42318 | #FF7A6E | Delete, validation errors |
| segmentSelected | #FFFFFF on #DDE5ED | #2A3B4C (text #E6EDF3) | Selected filter segment |

Values follow the Coastal Deep palette in the Styling Guidelines, which is the source of truth for colors. Dark values must pass the contrast check in section 12. The document page and PDFs always use the light paper colors (PLAT-05, PDF-07).

### 10.2 Components

- StatusLine(DisplayStatus): the status word in its color plus a detail in secondary text ("Unpaid · Due Dec 18"); no capsule; accessibility label spells out the status (LIST-04). StatusEmphasis adds a fill only on detail screens where the status is the task.
- AmountText: right-aligned, tabular figures (.monospacedDigit()), so amounts line up in lists.
- TotalBand: the Stone (#ECEAE6) band behind the total, drawn by the PDF layout engine, thumbnails and the editor page, never in app chrome. There is no rule above the totals (PDF-09; the earlier ChambrayRule is removed).
- PrimaryActionButton, SecondaryActionButton: at least 52 points tall (Styling Guidelines 2.5); every other target at least 44 points; Dynamic Type aware.
- UnitPicker and CategoryPicker: grids that switch to vertical stacks at accessibility sizes.
- ThumbnailView: fixed aspect ratio, dashed border for drafts.
- Typography: system text styles only (.body, .headline, .caption) so Dynamic Type works everywhere (VIS-02).

### 10.3 Bars

Bars are the system's, with its glass (VIS-04; Styling Guidelines section 11; owner, December 18).

- System toolbars and toolbar items first. `safeAreaBar` only where a toolbar cannot do the job: a sheet's pinned actions, and the editor's and Preview's main buttons, which are full width and 52 pt tall.
- `.glassProminent` with the accent tint for the one main action in a bar; `.glass` with an accent-colored label for other labelled buttons. Icon-only items in the top bar get no tint from the app.
- No `.background`, `Divider` or `.shadow` on a bar. The scroll edge effect is left on automatic.
- As built (December 18), in `DesignSystem/Buttons.swift`: `BarLabel(_:systemImage:)` is a bar button's symbol and title, an HStack and not a `Label`, because a toolbar draws a `Label` as its symbol alone whatever its label style; `barMainAction()` is `.glassProminent` with the accent tint; `barLabelledAction()` gives the label the accent color and leaves the glass to the bar. New on Documents is a toolbar item with `BarLabel` and `barMainAction()`, after a flexible `ToolbarSpacer`. Preview in the editor (`bottomBar`) and Finalize in Preview (`finalizeButton`) are in a `safeAreaBar` with 16 pt side padding and no background or divider; their labels take `pinnedBarLabel(fills: true)`, which gives the headline font, the bar's width and a height that brings the glass button to 52 pt or more; Describe the Job takes `pinnedBarLabel()` and `barLabelledAction()`, which also sets `.glass`. Preview is the word alone. The dialog for Finalize stays on the button; the unfinished-lines and missing-name sheet moved to the screen.
- `PrimaryButtonStyle` and `OutlinedButtonStyle` are for buttons in the content only: empty-state cards, the action pair on a finished document, and sheets' in-content buttons.

---

