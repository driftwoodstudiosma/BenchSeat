# Out Loud Invoicing handoff note

_Current state only, 40 lines at most. `/wrap-up` rewrites this file at the end of each session; it is never appended to. How things got here is in git and in `History/`._

_Last updated December 19, 2026._

## Now

- **Documents:** Requirements 1.84, Technical Design 1.75, Styling Guidelines 0.65 (all December 18).
- **Latest round:** Round 32, App-wide edge cases (December 18). The last commit is "edge cases" (December 19).
- **December 19, documents reorganized to cut session reading.** No behavior, rule, ID or section number changed. The three large documents are now an index plus one file per section; change histories and the old handoff note moved to `History/`; the UI rules moved from `CLAUDE.md` to `.claude/rules/ui-rules.md`; the design canvas notes moved to `Design/Out Loud Invoicing design canvas guide.md`; the Word copies were removed. Not committed yet: the owner commits.

## Next

- Not set. The owner names the task at the start of the session.
- Open steps are listed by round in `Steps still to do/Steps still to do.md`. Every one of its 32 rounds still has open steps.

## Open

Carried over from the December 18 note and not rechecked:

- **Four points from the app-wide edge cases round** wait for the owner's word (see its handover and Round 32).
- **The owner's list from the December 13 review:** `Claude outputs/Out Loud Invoicing items waiting for the owner.md`.
- **Subtotal on PDF screens.** Subtotal and Tax show only when tax applies (EDIT-11, PDF-03); the PDFs on screens 04, 24 to 33 and 45 and the template images on 35b and 35c still show Subtotal.
- **No screen shows an invoice's due date being picked** (DATE-02).
- **Golden screens show the old capitals** until they are redrawn; Styling Guidelines section 3.3 wins over the picture for capitalization.

## Watch out

- The editor screens from the December 16 round and Round 20, and Numbering screens 39 and 39b, are not redrawn: the requirements and Styling Guidelines win over those golden screens.
- Old canvas boards above "Every screen" are history; don't update them.

## Verify

- In a new Claude Code session, `/context all` should list `CLAUDE.md` under Memory files, and `.claude/rules/ui-rules.md` should appear there after a file under `OutLoudInvoicingCodebase/OutLoud/` is opened. Not checked yet.
- `Scripts/ci.sh` has not been run since the reorganization. Only documents changed.

## Deferred on purpose

App icon and logo mark; monetization and payments, including partial payments; Teams and Android (Requirements 27.1); a Mark Paid button on list rows; Spanish (after 2.0).
