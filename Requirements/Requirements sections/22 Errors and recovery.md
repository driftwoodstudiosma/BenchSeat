## 22. Errors and recovery

#### ERR-01 · Saving fails

**Priority:** Must

If a save fails, the app keeps the user's text on screen, shows a short message with Try Again (Couldn't Save That Change, with Try Again and Cancel), and never shows a document as finalized unless finalizing fully succeeded.

Only a failed save offers Try Again (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). An action that can no longer be done, because the document is gone or is now in another state, shows no alert, since trying again would fail the same way: it ends quietly, and the screen shows the document as it now is, or Documents if it is gone. Where the user tapped Undo, a plain message with no button says That Undo is no longer available. Undo applies only while the document is still in the state the undone action left it in, so it is refused after another change: Mark Paid, then Mark Unpaid from the menu, then Undo on the first message.

When a save fails for lack of space, the alert keeps its title and adds the message There's no space left on this iPhone. (this iPad on an iPad; ERR-02). A finalize that fails after Use 30 days and finalize (SEND-10) leaves the draft with the date the user picked. A failure is logged by its type and code only, never with document or customer data.

**Acceptance**

- [ ] A simulated store failure during finalize leaves the document as a draft with no number consumed.
- [ ] Mark Paid, then Mark Unpaid by another path, then Undo on the first message: nothing changes, and "That Undo is no longer available." shows with no button.
- [ ] Undo for a document that is gone shows no Couldn't Save That Change alert.
- [ ] A save that fails for lack of space shows Couldn't Save That Change with "There's no space left on this iPhone."
- [ ] A finalize that fails after Use 30 days and finalize leaves the date the user picked.

#### ERR-02 · Storage full

**Priority:** Must

If the device is out of space, the app says so and keeps unsaved text on screen. A save that fails for lack of space names the cause in the alert: There's no space left on this iPhone. (ERR-01; owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). A Not saved yet mark on the editor page was also suggested and is not built: it is a visible change to the page and waits for the owner (Items waiting for the owner).

**Acceptance**

- [ ] Filling the device and finalizing shows the storage message.

#### ERR-03 · PDF unavailable

**Priority:** Must

If a finalized document's PDF has not yet downloaded from iCloud, its row shows Downloading and the PDF opens when it arrives. If it cannot be retrieved, the row says so and offers Try Again.

**Acceptance**

- [ ] On a newly set-up device, older PDFs show Downloading and then open.

#### ERR-04 · Logo import fails

**Priority:** Must

If a chosen image cannot be read, or is in a format the app does not support (such as SVG), the app says so, suggests saving the logo as a PNG or JPEG, and keeps the previous logo; with no logo yet, the message doesn't mention one.

**Acceptance**

- [ ] Choosing a corrupt file keeps the old logo.

#### ERR-05 · Share cannot be prepared

**Priority:** Must

If the PDF cannot be prepared for sharing, printing or saving (Share, Print or Save to Files; for example, the temporary file cannot be written because storage is full), the app shows a confirmation (the standard iOS presentation, ADAPT-05) titled Couldn't Prepare the PDF, with the message Nothing was changed. Check that your iPhone has free space, then try again., and Cancel and Try Again (screen 28b). The message names the device it is shown on: your iPad on an iPad. The document and its stored PDF are unchanged, and no share sheet, print panel or save screen opens. A save that iOS reports as failed shows the same question (SEND-15). Try Again repeats the action that failed. A finished document whose stored PDF is not on the device never reaches this question: its Share, Print and Save to Files are disabled and its screen says why (LIFE-02; owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj).

**Acceptance**

- [ ] A simulated write failure when sharing INV-0042 shows the alert; Try Again opens the share sheet once the write succeeds; the document is unchanged.
- [ ] On an iPad the message reads Check that your iPad has free space.
- [ ] The same failure on Print or Save to Files shows the same question; Try Again opens the print panel or the save screen.

#### ERR-06 · Documents cannot be opened

**Priority:** Must

If the store cannot be opened at launch (for example it is damaged, or an update could not migrate it), the app shows one screen in place of Documents: Couldn't Open Your Documents, the line Your documents are still on this iPhone. Nothing has been deleted., and one button, Try Again. A More menu (•••) in the navigation bar holds Share Diagnostics (SET-04): the screen does not offer it, so the user is not asked to do anything with it, but support can point to it, since Settings cannot be reached from this screen. (Owner, December 14.) The app never starts a new, empty set of documents in their place.

**Built now, in a small form** (owner, December 18; App-wide edge cases; https://claude.ai/artifact/AurW68BzL6xjjvkZBRMNUj). The full recovery screen waits for sync (M9); until then the screen has the title, Try Again and the ••• menu with Share Diagnostics. Try Again makes the store again and, when it opens, puts Documents in place with no restart. The diagnostics file is written with no store: it leaves the document counts out and says why the store did not open, as the error's type, domain and code only, never a document or customer value. Nothing on this screen deletes or resets anything. The line under the title (Your documents are still on this iPhone. Nothing has been deleted.) is not on the small screen yet (Steps still to do, Round 32).

**Acceptance**

- [ ] A simulated store failure at launch shows the screen; Try Again opens Documents once the store opens.
- [ ] Try Again opens Documents without restarting the app.
- [ ] With no store, the shared diagnostics file names the error's type, domain and code and holds no document counts.
- [ ] The screen shows Try Again and no other button; its ••• menu holds Share Diagnostics, which opens the share sheet with the diagnostics file.
- [ ] No new store file is created while the screen shows.

---

