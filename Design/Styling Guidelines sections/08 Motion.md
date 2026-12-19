## 8. Motion

The list's Top bubble fades in and out in about 0.2 seconds, like the Undo message, and never slides; with Reduce Motion it appears and goes at once (LIST-13).

Standard iOS navigation, sheet and keyboard transitions. For custom behavior, move only what the user just acted on.

- Adding a line reveals it in place. The total updates directly, never counting up.
- A complete line just added keeps the open line's pale blue until its sheet starts to close, then fades to plain in about 1 second, with no hold (EDIT-10; one constant, tuned between 0.8 and 1.2 seconds). A line that must scroll into view starts once it is on screen. With Reduce Motion the blue stays 1 second and goes.
- A line that closes unfinished shows its ochre outline, fill and note at once: no blue first, no fade (VAL-04). A line never turns from new to warning.
- Reordering follows the finger and settles once when released.
- Changing the Documents filter swaps the rows; the header and filter stay still. The list never slides.
- When a document moves to the top after an action or a synced change, the row moves with a short, plain animation, never while a finger is on the list, and the list never scrolls by itself.
- A line from a description keeps a pale blue background until the user reviews it.
- While listening, a small live waveform shows the microphone level. No pulsing orb.
- A checkmark confirms that a PDF was saved. No confetti.
- Quick, reversible actions (Mark Paid, Mark Unpaid, Paid On…, Mark Open Again, Delete Draft, Delete Estimate, Remove Logo, adding voice lines) confirm with a dark toast and Undo for about five seconds instead of a dialog (section 8.1).
- With Reduce Motion on, custom state changes appear immediately.

### 8.1 Undo or ask first

Decided by the owner, December 16. Every action that changes something gets exactly one of four treatments. Apply the same rule to every new action.

| Treatment | When | What the user sees |
| --- | --- | --- |
| Undo | The result is on screen and fully reversible | The action happens at once, with the dark toast: message · Undo, for about five seconds. The toast shows above sheets too, so its Undo is always reachable. Restore in Recently Deleted uses the same toast with Show in place of Undo, which opens what came back (Requirements LIFE-08). Paid On… is here: "Paid date changed · Undo" (Requirements LIFE-11). With VoiceOver or Switch Control the toast stays 15 seconds and does not leave while it has accessibility focus (Requirements A11Y-02) |
| Explain | Reversible, but it makes another document or changes a status later, which the button doesn't show | A standard confirmation (Requirements ADAPT-05) with a title, a message that says what will happen, buttons that name the result, and Cancel. Nothing destructive in style |
| Warn | No way back | A confirmation with the destructive button and the words "This can't be undone." Only Void Invoice, Delete Now, Reissue with a New Number, Discard Changes? when the numbering sheet is cancelled with changes (Requirements NUM-07) and Reset Test Data in tester builds (Requirements VOICE-92) |
| Nothing | The next screen or the control itself is the way back | No question and no toast. Print is here: the system print panel is where people choose, and cancelling it changes nothing. Save in the numbering sheet is here too: Next Number can be changed again at any time |

Finalizing is an Explain: one confirmation, then the finished document. No toast follows, because the Finalized card on the document says what happened.

Two wording rules for every question: the message says what happens (never a title alone), and the buttons name the result (Start New Version, Start Another Invoice), never Yes, OK or Continue. Requirements section 9.2 lists which actions take which treatment.

Only a failed save offers Try Again. An Undo that no longer applies, because the document changed again or is gone, shows the toast with no button, "That Undo is no longer available."; any other action that can no longer be done ends quietly, and the screen shows the document as it now is (owner, December 18; App-wide edge cases; Requirements ERR-01).

In a flow of several steps, say each fact once, at the step where it matters; a banner that stays on screen may restate where the person is. Replace with New Version is the model: the confirmation says what will change, the banner says where you are, and the finalize note says what happens now (owner, December 16).

---

