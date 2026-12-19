## 16. Layout on iPad and iPhone Duo

#### ADAPT-01 · Compact width

**Priority:** Must

On iPhone and folded iPhone Duo, screens stack: list, then document; the line sheet slides up from the bottom. Side-by-side button pairs (SEND-04) stack, filled button first, at accessibility text sizes or when a label would not fit.

A folded iPhone Duo is compact width, but its outer display is wider and shorter than other iPhones. There, iOS moves the status bar and the toolbar (Back, Share, More, Settings) to a bar down the side of the display. The app lets the system do this and does not draw its own version. Buttons with text labels (New, Describe the Job, Preview, Cancel, Done) stay in horizontal bars, because iOS only moves icon buttons to the side; the search field goes wherever iOS places it. Less of the page is visible at once, so every screen scrolls.

**Acceptance**

- [ ] All flows in this document work at compact width.
- [ ] On a folded iPhone Duo, every toolbar action is reachable from the side bar or its overflow menu, and no content sits under the side bar or the camera.


#### ADAPT-02 · Regular width

**Priority:** Must

On iPad and unfolded iPhone Duo, the list and the selected document appear side by side. The line sheet appears as a side panel next to the page; Add Line Item opens it on the new row, as on iPhone (EDIT-09).

Describe the job and the New sheet appear as centered form sheets (screen 46b). Finalizing shows no sheet: the Finalized card sits at the top of the document's pane (SEND-09). Preview replaces the document in the document pane, with Edit to go back, because it is a page rather than a task. The Top bubble (LIST-13) sits at the bottom of the list column, above that column's bottom bar, never in the document pane. Settings is pushed in the list's column, as on iPhone (SET-05, decided December 14, replacing the form sheet). The top of the list follows the same rules in the list column: the large Documents title, the owed total under it, and the title menu once scrolled (LIST-06, LIST-07).

On an open iPhone Duo the inner display is regular width whichever way it is held. Held wide, the list keeps its bar across the top and iOS places the document's toolbar down the side of the display; the line panel and centered sheets keep horizontal bars. Held tall, bars stay across the top as on iPad. When the device is half folded, the list and the document take equal halves so that nothing sits in the fold; the standard split view does this by itself. When Out Loud Invoicing shares the inner display with another app (Split View), it uses whichever layout fits the width it is given.

In the document pane, a PDF is shown as a page at actual size or smaller, centered (SEND-12), and the editor page is capped at the real page's width and centered (EDIT-01). Neither stretches to fill a wide pane.

**Acceptance**

- [ ] Selecting a row on iPad shows the document beside the list.
- [ ] Editing a line on iPad shows the sheet as a side panel, with the whole page visible.
- [ ] On iPad, Describe the job opens as a centered form sheet over the list and document.
- [ ] On an open iPhone Duo, the list and document appear side by side held wide and held tall, and no control or line of the document sits in the fold when the device is half folded.

#### ADAPT-03 · Folding and resizing

**Priority:** Must

Folding or unfolding iPhone Duo, half folding it, rotating, entering or leaving Split View, or resizing a window keeps the open document, scroll position, open line and any typed text. iOS reports each of these as a change of size, not as the app closing, and the app treats them the same way.

**Acceptance**

- [ ] Unfolding iPhone Duo while typing a line description keeps the text and the open line.
- [ ] Folding iPhone Duo with Describe the job listening keeps the sheet open and the words heard so far.

#### ADAPT-04 · Keyboard and pointer

**Priority:** Should

On iPad with a hardware keyboard, Command-N starts a new document, Command-F focuses search, Return in the line sheet's last field means Add Another Line (LINE-07), and Escape closes the sheet. Command-P prints a finished document and does nothing on a draft, in the editor or in Preview (SEND-07). Command-S opens Save to Files for a finished document and does nothing on a draft (SEND-15). Shift-Command-P opens Preview from the editor. There is no shortcut for the list's Top bubble: the status bar tap and the bubble cover it (LIST-13). Shift-Command-S shares a finished document, Shift-Command-D opens Describe the job in the editor, and Command-D duplicates the selected document for the same customer, the first of Duplicate's two choices (NEW-07). All appear in the menu shown when Command is held.

**Acceptance**

- [ ] Each shortcut works with a hardware keyboard attached.
- [ ] Command-P on INV-0042 opens the print panel; in the editor and in Preview it does nothing.
- [ ] Command-S on INV-0042 opens the system save screen; in the editor and in Preview it does nothing.

#### ADAPT-05 · Follow the system layout

**Priority:** Must

Layout depends only on the space the app is given (size classes, safe areas and the size of its window), never on which device it is, which way it is turned, or a fixed screen size. Screens are built from standard containers (split view, navigation stack, toolbar, inspector, sheet) so that iOS can place bars, avoid cameras and folds, and support devices and poses that do not exist yet. Every toolbar button has both a symbol and a title, so iOS can show it in a top bar, a side bar or an overflow menu. Where a golden screen for iPad or iPhone Duo and the standard behavior of the current iOS disagree, the system behavior wins and the golden screen is redrawn. The same holds on iPhone for confirmations, alerts, menus and sheets: they are built with the standard iOS presentations and appear however the current iOS shows them. The list's title and its menu are the system's own, placed by iOS in the list column on every device (LIST-07). A floating control such as the list's Top bubble (LIST-13) is placed by the safe area and the bar it sits above, never by fixed measurements. A golden screen fixes their wording and buttons, not a layout to rebuild by hand.

**Acceptance**

- [ ] No layout code checks the device model, the interface idiom, the interface orientation or the screen's dimensions.
- [ ] Every toolbar button has a symbol and a title.
- [ ] Before each release, and after each new iOS version or Apple device, scenario I is run on every pose of iPhone Duo in Xcode's Device Hub.

---

