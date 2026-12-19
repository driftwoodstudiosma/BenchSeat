# UAT personas

Simulated users who have tried Out Loud Invoicing in the iOS Simulator. Each one is a Claude agent given a persona and a goal, not a script, and not shown the requirements. Findings are in `UAT feedback.md`.

What a simulated user cannot test: real speech into Describe the Job (words are typed), iCloud sync between devices, real printing, real sending from the share sheet, and how the app feels in the hand.

## Round 1 (December 19, 2026)

Build: Debug, from the working tree as of this date. All simulators on iOS 27.2.

| ID | Persona | Simulator | Starting state | Aims at | Status |
| --- | --- | --- | --- | --- | --- |
| P1 | First-time user in a hurry | iPhone 15 | No fixture (real store, first launch) | First launch, Company setup, first estimate, preview, send, quit and reopen | Not run yet |
| P2 | Returning user chasing money | iPhone 16 | `-fixture documents` | Owed to you, Mark Paid and Undo, invoice from estimate, void, previous versions, numbering | Not run yet |
| P3 | Largest text, Dark mode, Reduce Motion, chose Quote | iPhone 17e | `-fixture quotes` | Truncation, contrast, clipped buttons, leftover "estimate" wording | Not run yet |
| P4 | Heavy Describe the Job user (typed) | iPhone Air | `-fixture empty` | Messy descriptions, odd numbers and units, Check the lines, Undo | Not run yet |
| P5 | The breaker | iPhone Duo | `-fixture currencies` | Fold postures, rotation, backgrounding mid-edit, very long names, huge amounts, two currencies | Not run yet |

## Personas not tried yet

- iPad user (split view, keyboard, pointer)
- VoiceOver user
- User on the minimum iOS (26); needs that simulator runtime downloaded
- User whose iCloud is off or full
