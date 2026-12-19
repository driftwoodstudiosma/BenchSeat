# Out Loud Invoicing UI modernization: handover for document updates

_For Claude Code. Written December 18, 2026._

## What this is

The owner reviewed the styling guide against Apple's current guidance and made the decisions below. Your job is to write those decisions into the project's documents. **This round is documents only: do not change Swift code, golden screens or the design canvas.** The code and picture work is listed in section 8 so you can record it in `Steps still to do`.

Background, sources and reasoning: `Claude outputs/Out Loud Invoicing styling guide evaluation.md`. Pictures: https://claude.ai/artifact/TPKvK52v9dA3pDUNicGsdn. Where this handover and the evaluation differ (for example the wording of the glass rule), this handover wins.

Line numbers below are from Styling Guidelines 0.60, Requirements 1.79, Technical Design 1.70 and `CLAUDE.md` as they stood on December 18. Find the text by its words if the lines have moved.

## Ground rules

- Follow the working rules in `CLAUDE.md`: Markdown files are the source of truth; never edit a `.docx`; keep existing requirement IDs; new behavior gets a new ID; add a change-history entry and bump the version in each document you edit (Styling Guidelines 0.61, Requirements 1.80, Technical Design 1.71, or the next free numbers).
- Change only what this handover names. If a passage you are told to change conflicts with another passage you were not told about, stop and list it for the owner. Do not resolve it by guessing.
- Mark each change in the change history as "owner, December 18; UI modernization".
- When finished, rebuild the `.docx` review copies with `tools/docx/` if pandoc and python-docx are available; if not, add that to `Steps still to do`.

## 1. The decisions

| # | Decision | Owner's words or basis |
| --- | --- | --- |
| D1 | Glass is banned in content and required in bars. The old blanket ban on "glass panels" is replaced. | Agreed (evaluation F1) |
| D2 | When this guide and current iOS disagree about a bar, sheet, menu, alert or the keyboard, iOS wins. Order of authority: iOS, the requirements, the styling guide, the golden screens. | Agreed (F3, F4) |
| D3 | The editor's bottom bar (Describe the Job, Preview) and Preview's bottom bar (Finalize) become the **system bottom toolbar**. iOS sizes and places the buttons. The 52 pt minimum does not apply to buttons in system bars. | "ok B for F2"; "i dont really care about glove size" |
| D4 | The finished document keeps both Shares: the outlined Share beside the main action, and the small Share in the top bar. No change. | "I like the ease of share" |
| D5 | Shadows: the paper shadow on thumbnails, the editor page, the preview page and the Company letterhead is unchanged. Only the wording changes, so the rule no longer forbids the shadow iOS draws under its own glass. | "the document thumbnails are a killer feature" |
| D6 | Color on glass: the one main action in a bar is tinted action blue with a white label. Other labelled buttons on glass keep **action-blue labels**. Keyboard helpers stay Ink. | "the color no longer goes along with our style" |
| D7 | Icon-only items in the top bar (back, More, Share, the gear) take the system's color. The app sets no tint on them. | Inferred from "if its just the one [exception]". **Confirm with the owner before writing it; see section 9.** |
| D8 | Describe the Job sheets: the pinned actions at the bottom are a bar. Type Instead and Talk More are glass buttons with action-blue labels; Done Talking and Add (n) Lines are the tinted main action; Cancel is the system's cancel button. | Agreed (F11). Talk More and Add (n) Lines follow from the same rule; they were not drawn on the canvas. |
| D9 | Keyboard bar: the color and order rules stay. The ban on shadow is dropped for anything iOS draws. Trying the system's keyboard toolbar for the helpers is a code step, decided after it is seen on a device. | Agreed (F7) |
| D10 | Tidy-ups: delete the keyboard hex values; reword "no card inside a card"; add the glass accessibility settings to the checklist; fix the three-word label rule; add clear icon variants; move the change history out of the guide. | Agreed (F8, F9, F10, F12, F13, F14) |

## 2. Styling Guidelines (`Design/Out Loud Invoicing Styling Guidelines.md`)

### 2.1 Section 1: add the precedence rule (D2)

Add after the paragraph that ends "Rules marked Hard are never broken; rules marked Default apply unless a person decides otherwise for a specific screen.":

> **iOS comes first.** When these guidelines and the current iOS disagree about how a bar, sheet, menu, alert or the keyboard looks or behaves, iOS wins. Order of authority: iOS, then the requirements, then these guidelines, then the golden screens. Golden screens fix the content and wording of system bars and sheets, never their look.

In the note at line 146, keep "When a written rule and a golden screen disagree, raise it; do not guess." and add: "The one case that needs no question: a bar, sheet, menu, alert or keyboard is drawn as iOS draws it."

### 2.2 Section 11: replace the first row (line 630) with two rows (D1, D5)

| Rule | Why it exists | Strictness |
| --- | --- | --- |
| No gradients, glowing borders, blur, glass or material effects on content. Content is everything on the surface of a screen or sheet: rows, cards, the page, fields and the buttons among them. | The document and the money are the focal point. Effects on content are the clearest sign of a generated app. | Hard in the app. Designer-made identity work (the icon, App Store imagery) is exempt. |
| Bars are the system's, and so is their glass. A bar is anything pinned to an edge with content passing under it: the navigation bar, the bottom toolbar, a sheet's pinned actions, the keyboard bar, and floating bar-style buttons such as Top. Use system toolbars and toolbar items first; where the app must place a bar itself, use `safeAreaBar` with the `.glass` and `.glassProminent` button styles. Never a custom bar background, a divider above a bar, a hand-built glass effect or an added shadow. | iOS draws its bars this way. A flat custom bar under a glass top bar looks unfinished, and a custom bar background interferes with the system's scroll edge effect. | Hard |

### 2.3 Section 11: "Shadows only on things that represent paper" (line 637) (D5)

Change the rule text to: "Shadows the app draws are only for things that represent paper". Keep the reason and the letterhead sentence. Add to the reason: "The shadow iOS draws under its own glass bars and buttons is the system's and is not covered by this rule." Change nothing in section 4.2 (the thumbnail specification).

### 2.4 Section 11: "No card inside a card" (line 636) and section 4.1 (line 309) (D10)

Rule text becomes: "Don't nest containers by default; a container inside another needs a reason. No stacks of cards as the default container." Keep it Default and keep the listed exception for editor lines. In 4.1, change "No card inside a card. Use a divider or a change in spacing." to "Don't nest containers by default: use a divider or a change in spacing first." and keep the rest of the bullet.

### 2.5 Section 2.8 checklist (D1, D10)

- AI-tells scan (line 143) becomes: "None of the patterns in section 11 appear in the content: gradients, glass or blur on cards and rows, pills everywhere, nested cards, sparkles, eyebrow labels, hype words, decorative motion. System bars and their buttons are glass and are not part of this scan."
- Sunlight test (line 139): add "Checked again with Reduce Transparency, with Increase Contrast, and with Liquid Glass set to Tinted in the Settings app: every bar button is still readable."

### 2.6 Section 2.5 targets (D3, D10)

- Targets (line 108) becomes: "At least 44 by 44 pt everywhere. Primary buttons in the content and line-sheet fields are at least 52 pt tall. Buttons in system bars are the size iOS gives them."
- Sunlight (line 109): after "(WCAG AAA)" add "in the content"; add the sentence "Text on system glass is the system's to keep legible."
- Words (line 110): replace "Button labels of three words or fewer." with "Button labels short enough to fit on one line at the default text size."
- Actions row: no change. The outlined Share beside the main action stays (D4).

### 2.7 Section 4: bars (D3, D6, D7, D10)

Add a paragraph after "**The Top bubble is the system's too.**":

> **Bottom bars are the system's.** Documents (Search and New), the editor (Describe the Job and Preview) and Preview (Finalize) use iOS's own bottom toolbar, with toolbar items that each have a symbol and a title. iOS sizes them, groups them and moves them where the device calls for it. The one main action (New, Preview, Finalize) is the prominent, tinted button at the trailing side. Describe the Job is a glass button with an action-blue label. Never a custom strip, background or divider.

In "**The keyboard is the system's.**" (line 302): delete the sentences that give hex values for the keyboard tray and keys in light and dark mode ("in light mode a light gray tray (#D3D9DF) … they never appear in app code."). Replace with: "Golden screens and mockups show the keyboard from a screenshot of a real device."

### 2.8 Section 4.4.1 keyboard bar, rule 2 (line 362) (D9)

Change "**No shadow, gradient, glow or color literal** on a helper; shadows are for paper." to "**No gradient, glow or color literal** on a helper, and no shadow added by the app; if iOS draws the helpers as a system group, its glass is the system's." Leave the rest of 4.4.1 as it is, including rule 1 (helpers are neutral, Ink text) and rule 3 (one filled action).

### 2.9 Section 4.5 Describe the job (D8)

- Step 1, "What the user sees": replace "Sheet over the dimmed editor: Cancel, Describe the Job, elapsed time." with "Sheet over the dimmed editor: the system's cancel button, Describe the Job, elapsed time." Replace "then Type Instead (text button with a keyboard symbol) and Done Talking (filled)." with "then, pinned as the sheet's bottom bar, Type Instead (glass, action-blue label, keyboard symbol) and Done Talking (the tinted main action)."
- Step 2: replace "Talk more (outlined, mic) and Add 3 lines (filled)." with "Pinned as the sheet's bottom bar: Talk More (glass, action-blue label, mic) and Add 3 Lines (the tinted main action)." Keep the existing capitalization of these two labels if the String Catalog already differs; do not rename anything.

### 2.10 Section 5 color (D6, D7)

- Palette table, Action blue row, "Used for": change "actionable toolbar and share icons" to "share icons in rows, labels on glass buttons". (Only after D7 is confirmed.)
- Section 5.1, add two bullets after "Blue text or icons on quiet interactive controls.":
  - "On glass: the one main action in a bar is tinted action blue with a white label. Other labelled glass buttons (Describe the Job, Type Instead, Talk More, Top) have action-blue labels. This is the app's one departure from iOS's default of neutral labels on glass."
  - "Icon-only items in the top bar take the system's color; the app sets no tint on them." (Only after D7 is confirmed.)

### 2.11 Section 12 (line 657) (D10)

Change "(light, dark and tinted)" to "(light, dark, clear and tinted, built from layers as iOS now composes icons)".

### 2.12 Change history (D10)

Move the whole **Change history** bullet (line 9) into a new file, `Design/Out Loud Invoicing Styling Guidelines change history.md`, one version per line. In the guide, leave: "**Change history:** see `Out Loud Invoicing Styling Guidelines change history.md`." Add the 0.61 entry to the new file. Do not consolidate or move any rules in this round.

## 3. `CLAUDE.md`, UI rules

- Line 62, replace the first sentence ("No gradients, glowing borders, glass panels or layered shadows on custom controls.") with: "No gradients, glowing borders, blur, glass or material effects on content (rows, cards, the page, fields and the buttons among them). Bars are the system's and use its glass: system toolbars and toolbar items first, or `safeAreaBar` with `.glassProminent` for the one main action and `.glass` for the others; never a custom bar background, divider or hand-built glass." Keep the cream and beige sentence.
- Line 64 becomes: "Shadows the app draws are only for things that represent paper: document thumbnails, the editor page, the preview page. The shadow under system glass is iOS's."
- Line 56: change "52 pt primary targets" to "52 pt primary targets in the content". After the first sentence add: "Golden screens fix the content and wording of bars, sheets and the keyboard, not their look: those are drawn as iOS draws them."
- Line 58: after "Native iOS 26 components first: navigation bars, lists, toolbars, search, sheets, forms." add: "Where the styling guide and current iOS disagree about a bar, sheet, menu, alert or the keyboard, iOS wins on every device."
- Add one bullet: "On glass, tint only the one main action; other labelled glass buttons have action-blue labels; keyboard helpers stay Ink."

## 4. Requirements (`Requirements/Out Loud Invoicing Requirements v2.md`)

- **New requirement in section 19**, with the next free VIS number (VIS-04 if unused): "System bars. Navigation bars, bottom toolbars, keyboard bars and a sheet's pinned actions are iOS's own, with its glass. The app adds no background, divider or shadow to a bar. One action per bar is tinted. Content (rows, cards, the page) has no glass, blur or material effect." Acceptance: no bar in the app has a custom background or a divider above it; with Reduce Transparency on, every bar button is readable.
- **PLAT-05:** add the acceptance line "No bar has a custom background; bars are drawn by iOS (VIS-04)."
- **EDIT-01** (line 628): "Preview is a filled button at the bottom of the editor, with Describe the Job outlined beside it" becomes "Preview is the prominent button in the system bottom toolbar, with Describe the Job as a glass button beside it".
- **VOICE-01:** it says the button sits beside Preview at the bottom of every draft editor and, on iPad, "in the same place, at the bottom of the document pane". With D3 the two are toolbar items and iOS places them (ADAPT-05). Reword to: "A Describe the Job toolbar item with a microphone symbol sits with Preview in the editor's bottom toolbar on iPhone; on iPad and iPhone Duo, iOS places the toolbar (ADAPT-05)." Keep the keyboard shortcut and the acceptance line. **This changes where the buttons can appear on iPad and iPhone Duo; see section 9, question 2.**
- **Finalize in Preview** (section 10; find where the Finalize button's place is stated): the button is the prominent item in Preview's system bottom toolbar.
- **Line 2951** (core test builds): check the wording about the editor's Preview button still reads correctly with a toolbar; change only the placement words.
- **Section 18 Accessibility:** add an acceptance line for Reduce Transparency, Increase Contrast and the Tinted glass setting.
- **VIS-03:** "light, dark and tinted variants" becomes "light, dark, clear and tinted variants".
- **Section 28 decision log:** add one row per decision D1 to D10, dated December 18.
- **Do not change:** SEND-04 and line 1726 (the outlined Share beside the main action stays, D4); line 865 (44 pt and 52 pt in the line sheet); the keyboard bar row at line 4270.

## 5. Technical design (`Design/Out Loud Invoicing Technical Design v2.md`)

- **Line 1598:** it says Describe the Job and Preview are "content pinned with safeAreaInset, not toolbar items, so they stay horizontal in every pose". Replace with: they are `ToolbarItem`s in `.bottomBar`, each with a symbol and a title, with a `ToolbarSpacer` between them; Preview is the prominent item; iOS places the bar on iPad and iPhone Duo (ADAPT-05). New on Documents is unchanged.
- **Section 10, Design system implementation:** add a short "Bars" part: system toolbars first; `safeAreaBar` only where a toolbar cannot do the job; `.glassProminent` with the accent tint for the one main action; `.glass` with an accent-colored label for other labelled buttons; no `.background`, `Divider` or `.shadow` on a bar; the scroll edge effect is left on automatic. State that `PrimaryButtonStyle` and `OutlinedButtonStyle` are for buttons in the content only (empty-state cards, the action pair on a finished document, sheets' in-content buttons).
- **Editor files note (line 1676)** and **Preview (line 1734 area):** "the bottom bar" becomes "the bottom toolbar items".
- **Describe the Job views:** record D8 where the sheet's buttons are described.
- **Line 1622 (Documents):** add "Check on a device whether New should use `.glassProminent` in place of `.borderedProminent`."
- **Do not change:** line 1749 (`ActionPair`, two 52 pt buttons with Share outlined, D4) and line 1625 (the Top bubble already uses `.glass`).

## 6. `HANDOFF.md`

Add a dated entry: what was reviewed, decisions D1 to D10 in one line each, the path of the evaluation file and this handover, and the canvas link. Note that golden screens still draw bars flat until they are redrawn.

## 7. `Steps still to do/Steps still to do.md`

Add a round "UI modernization (December 18)" and copy the steps from section 8 into it as unticked boxes. In the December 18 keyboard round, the open item "**Owner: glass buttons on the keyboard bars.** … Set aside for a wider UI discussion" is now answered by D9: tick it and point to the new round.

## 8. Work that follows the documents (record it, do not do it now)

Code:

- [ ] `EditorView`: remove `bottomBar` and its `.safeAreaInset`; add Describe the Job and Preview as bottom toolbar items (D3, D6). Keep `preview-button` and the `#if VOICE` flag.
- [ ] `PreviewView`: remove `finalizeBar`'s background and divider; Finalize becomes the prominent bottom toolbar item (D3). Keep the confirmation dialog anchored to the button.
- [ ] Describe the Job sheets: pinned actions as a bar with `.glass` and `.glassProminent`; the system's cancel button (D8).
- [ ] Keyboard bars: try the helpers as a system keyboard toolbar group with Ink labels; keep today's capsules if it reads worse (D9).
- [ ] Documents: try `.glassProminent` for New.
- [ ] `Scripts/lint.sh`: add a check for `.background(` or `Divider()` inside a view named for a bar, if a reliable pattern exists.
- [ ] Update UI tests and any snapshot that shows a bottom bar.

Device checks (light and dark, Reduce Transparency, Increase Contrast, Liquid Glass set to Tinted):

- [ ] The action-blue label on glass is readable with a white page under the bar and with the dark background under it.
- [ ] How iOS draws the top-bar icons with no tint set, and how it draws the sheet's cancel button.
- [ ] iPad and iPhone Duo: where iOS puts Describe the Job and Preview.

Golden screens to redraw from a real build (bars only). **Owner: a separate design session the owner will start, not Claude Code.** Record these in `Steps still to do` with that note and leave them unticked:

- [ ] 05 and its lettered screens, 07 to 09: Search, New and the Top bubble.
- [ ] 12 to 14 and their lettered screens: the editor's bottom toolbar.
- [ ] 19 to 23 and their lettered screens: the Describe the Job sheet's bar and cancel button.
- [ ] 24 and its lettered screens: Finalize.
- [ ] 15 to 18, 13b, 36c: the keyboard, from a device screenshot.
- [ ] iPad and iPhone Duo screens that show any of these bars.

## 9. Questions for the owner (ask before writing the affected lines)

1. **Top-bar icons (D7).** The golden screens draw back, More, Share and the gear in action blue. D7 leaves them to iOS. The owner said the blue labels could pass "if its just the one" exception, which points to D7, but did not say it outright. Confirm, then write sections 2.10 and the D7 row.
2. **iPad and iPhone Duo (D3).** Today's design pins Describe the Job and Preview to the bottom of the document pane in every pose, on purpose (VOICE-01, Technical Design line 1598). As toolbar items, iOS may move them, for example to the side bar on a folded iPhone Duo. Option B was chosen from iPhone pictures. Confirm the owner accepts iOS placing them on the other devices.
3. **How far "glove size" goes.** The owner's message was cut off after "i dont really care about glove size for". This handover applies it to buttons in system bars only. The 52 pt minimum for primary buttons in the content and for line-sheet fields is unchanged. Ask whether it should be dropped there too.

## 10. Done when

- The five documents in sections 2 to 7 are updated, each with a version bump and a change-history entry.
- No Swift file, golden screen or `.docx` was edited by hand.
- A search of the Markdown files for "glass panels" finds only change-history lines.
- The three questions in section 9 are answered, or the lines that depend on them are left unchanged and listed as waiting for the owner in `Claude outputs/Out Loud Invoicing items waiting for the owner.md`.
