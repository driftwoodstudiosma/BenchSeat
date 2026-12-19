# UAT feedback

Everything simulated users found while trying Out Loud Invoicing. Personas and devices are in `UAT personas.md`; screenshots are in `Screenshots/`.

## How to read this

Each item has an ID that never changes (`UAT-001`, `UAT-002`, ...).

| Field | Meaning |
| --- | --- |
| Type | **Bug**: breaks a requirement or plainly misbehaves. **Enhancement**: works as written, but a user struggled or wanted more. **Gap**: no requirement covers it; needs the owner's decision. **Wording**: copy that confused or broke a copy rule. **Not reproduced**: seen once, could not be made to happen again. |
| Severity | **High**: loses data, wrong money, crash, or blocks finishing a document. **Medium**: a user gets stuck or misled but can recover. **Low**: cosmetic or minor friction. |
| Found by | Persona ID and simulator. |
| Confirmed | Whether it was reproduced a second time, and on which simulator. |
| Requirement | The requirement ID it touches, or "None". |
| Recommended handling | What to do about it and why: fix now, fix with a named change, decide first, or leave. |
| Status | Open, Decided, Fixed, Won't fix. |

## Summary

No findings yet. Round 1 has not been run.

## Findings

## Not tested

- Real speech into Describe the Job (words were typed)
- iCloud sync between devices
- Real printing and real sending from the share sheet
- Physical feel: thumb reach, one-handed use, glare
