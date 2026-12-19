---
name: wrap-up
description: End-of-session wrap-up for Out Loud Invoicing. Rewrites HANDOFF.md as a short snapshot of the current state and proposes a commit message. Use when the owner says to wrap up, hand off or end the session.
---

# Wrap up the session

Do these in order. Do not commit: the owner makes the git commits.

1. **Check the documents match the work.** If this session changed behavior, architecture or a rule, the matching section file must already carry the change, its index file must show the new version, and one line for that version must be appended to the end of its change history in `History/`. Append with `>>`; do not read the history file.
2. **Rewrite `HANDOFF.md` from scratch.** Keep its headings (Now, Next, Open, Watch out, Verify, Deferred on purpose) and stay under 40 lines. Write the state as it is now, not what this session did:
   - **Now:** document versions, the latest round, anything half done and where it stands.
   - **Next:** the one task to start with and the files it touches, or "Not set".
   - **Open:** questions waiting for the owner. Drop any that were answered.
   - **Watch out:** traps found that are not yet written into a rule. If one belongs in a rule, put it in the rule and leave it out here.
   - **Verify:** what was not built, run or tested on a device.
   Remove anything that is finished or no longer true. Never append to the old text.
3. **Do not add history anywhere else.** No session diary, no "what we did" list in `CLAUDE.md`, `HANDOFF.md` or the section files.
4. **Tell the owner** in a few lines what changed (screens, documents) and what is still open, then propose one commit message that names the requirement IDs touched.
