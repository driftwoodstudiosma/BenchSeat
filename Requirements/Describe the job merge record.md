# Describe the job: where everything went

_Record of the December 13, 2026 merge into Out Loud Invoicing Requirements v2 (1.24) and Technical Design v2 (1.24)_

The standalone Describe the job requirements (86 requirements, DJ numbering), the standalone technical design and the problems page (42 problems) were merged into the main documents. The main documents are now the only source of truth; this file only records where each item landed. One requirement was added in the merge: VOICE-91, Test rounds and launch.

## Retired numbers

| Number | Was | Now covered by |
| --- | --- | --- |
| VOICE-10 | When the model is not ready | VOICE-09, VOICE-68 |
| VOICE-11 | When the device is not eligible | VOICE-12, VOICE-09 |
| VOICE-13 | Model errors | VOICE-09, VOICE-15, VOICE-69 |
| VOICE-18 | One clarifying question | Retired earlier; VOICE-55 asks no questions |

## Requirements

| Standalone ID | Title | Main Requirements |
| --- | --- | --- |
| DJ-DEV-01 | Voice on every supported device | VOICE-05 |
| DJ-DEV-02 | The basic reader is on every device | VOICE-12 |
| DJ-DEV-03 | Same flow everywhere | VOICE-20 |
| DJ-DEV-04 | Works offline | VOICE-21 |
| DJ-DEV-05 | English at launch | VOICE-22 |
| DJ-ENT-01 | Entry point | VOICE-01 |
| DJ-ENT-02 | Hint | VOICE-23 |
| DJ-ENT-03 | Microphone permission | VOICE-24 |
| DJ-LIS-01 | Listening screen | VOICE-02 |
| DJ-LIS-02 | Getting voice ready | VOICE-25 |
| DJ-LIS-03 | Lines build while talking | VOICE-17 |
| DJ-LIS-04 | Three-minute rounds | VOICE-26 |
| DJ-LIS-05 | Interruptions | VOICE-27 |
| DJ-LIS-06 | Microphones and other audio | VOICE-28 |
| DJ-LIS-07 | Silence and noise | VOICE-29 |
| DJ-LIS-08 | Start and stop feedback | VOICE-30 |
| DJ-TYP-01 | Typing instead | VOICE-04 |
| DJ-NUM-01 | Number forms | VOICE-31 |
| DJ-NUM-02 | Part hours, part days and minutes | VOICE-32 |
| DJ-NUM-03 | Ranges and vague amounts | VOICE-33 |
| DJ-NUM-04 | Corrections | VOICE-34 |
| DJ-NUM-05 | Trade words | VOICE-35 |
| DJ-NUM-06 | Filler and swearing | VOICE-36 |
| DJ-LINE-01 | One line per charge | VOICE-07 |
| DJ-LINE-02 | Any word order | VOICE-37 |
| DJ-LINE-03 | Rates and totals | VOICE-38 |
| DJ-LINE-04 | Charges with something missing | VOICE-39 |
| DJ-LINE-05 | Spoken sums and totals | VOICE-40 |
| DJ-LINE-06 | Categories | VOICE-41 |
| DJ-LINE-07 | Descriptions | VOICE-42 |
| DJ-LINE-08 | Other units | VOICE-43 |
| DJ-LINE-09 | Things that are not lines | VOICE-44 |
| DJ-LINE-10 | Words that made no line | VOICE-45 |
| DJ-LINE-11 | Same words, same lines | VOICE-46 |
| DJ-LINE-12 | "And" inside a name | VOICE-47 |
| DJ-SAFE-01 | Numbers must be heard | VOICE-08 |
| DJ-SAFE-02 | The app does the arithmetic | VOICE-48 |
| DJ-SAFE-03 | Doubtful numbers are marked | VOICE-49 |
| DJ-SAFE-04 | Fixing a doubtful number | VOICE-50 |
| DJ-SAFE-05 | A number is used once | VOICE-51 |
| DJ-SAFE-06 | No silent zero | VOICE-52 |
| DJ-CHK-01 | Lines at once | VOICE-03 |
| DJ-CHK-02 | What you said | VOICE-53 |
| DJ-CHK-03 | Line states | VOICE-54 |
| DJ-CHK-04 | Choosing lines | VOICE-55 |
| DJ-CHK-05 | Where a line came from | VOICE-56 |
| DJ-CHK-06 | Quick changes | VOICE-57 |
| DJ-CHK-07 | Talk more | VOICE-58 |
| DJ-CHK-08 | Cancel asks when lines are staged | VOICE-59 |
| DJ-CHK-09 | Many lines | VOICE-60 |
| DJ-CHK-10 | One conversion at a time | VOICE-61 |
| DJ-ADD-01 | Adding | VOICE-14 |
| DJ-ADD-02 | Marking added lines | VOICE-62 |
| DJ-ADD-03 | Undo | VOICE-19 |
| DJ-ADD-04 | If the draft changed elsewhere | VOICE-63 |
| DJ-AI-01 | Second opinion only | VOICE-06 |
| DJ-AI-02 | When its lines are shown | VOICE-64 |
| DJ-AI-03 | No notices and no blame | VOICE-09 |
| DJ-AI-04 | Used only where it is better | VOICE-65 |
| DJ-AI-05 | No dependence on it | VOICE-66 |
| DJ-ERR-01 | Nothing said is lost | VOICE-67 |
| DJ-ERR-02 | Pick up where you left off | VOICE-68 |
| DJ-ERR-03 | What the user sees | VOICE-15 |
| DJ-ERR-04 | Messages only when the user can act | VOICE-69 |
| DJ-PRIV-01 | On the device | VOICE-70 |
| DJ-PRIV-02 | Audio is never kept | VOICE-71 |
| DJ-PRIV-03 | The words stay on this device | VOICE-72 |
| DJ-PRIV-04 | Nothing in logs | VOICE-73 |
| DJ-PRIV-05 | Disclosures | VOICE-74 |
| DJ-SET-01 | Describe the job in Settings | VOICE-75 |
| DJ-SET-02 | No switches | VOICE-76 |
| DJ-ACC-01 | Typing is a full path | VOICE-77 |
| DJ-ACC-02 | When speech isn't working for someone | VOICE-78 |
| DJ-ACC-03 | VoiceOver | VOICE-79 |
| DJ-ACC-04 | Largest text and small screens | VOICE-80 |
| DJ-ACC-05 | Voice Control and Switch Control | VOICE-81 |
| DJ-ACC-06 | iPad | VOICE-82 |
| DJ-QUAL-01 | Graded on real descriptions | VOICE-83 |
| DJ-QUAL-02 | Reader bars | VOICE-84 |
| DJ-QUAL-03 | Speech bars | VOICE-85 |
| DJ-QUAL-04 | Speed | VOICE-16 |
| DJ-QUAL-05 | Devices and iOS versions | VOICE-86 |
| DJ-TEST-01 | Core test builds leave voice out | VOICE-87 |
| DJ-TEST-02 | Send this description | VOICE-88 |
| DJ-TEST-03 | Build label | VOICE-89 |
| DJ-TEST-04 | Improving the basic reader | VOICE-90 |

## Problems page

Mapped by topic.

| Problem | Title | Where it is answered |
| --- | --- | --- |
| A1 | Older iPhones can't talk at all | VOICE-05 |
| A2 | Trade words get misheard | VOICE-35 |
| A3 | Numbers are heard wrong or written oddly | VOICE-31, VOICE-49 |
| A4 | Job sites are loud | VOICE-28, VOICE-29, VOICE-85 |
| A5 | Headsets, AirPods and the truck | VOICE-28 |
| A6 | First use needs a download | VOICE-25 |
| A7 | Silence, noise only, or another language | VOICE-22, VOICE-29 |
| A8 | A crash or a closed app loses everything said | VOICE-67, VOICE-68 |
| B1 | Today's basic reader fails on normal speech | VOICE-37, VOICE-90 (changed by decision 2: trained from the start) |
| B2 | Rules alone never catch up | VOICE-90 |
| B3 | There is no training data | VOICE-83, VOICE-90; Technical Design 14.3 |
| B4 | Generated examples aren't real speech | VOICE-83, VOICE-88 |
| B5 | Corrections, totals, ranges and vague amounts | VOICE-33, VOICE-34, VOICE-40 |
| B6 | Things people say that aren't lines | VOICE-43, VOICE-44 |
| B7 | Time, Materials or Other? | VOICE-41 |
| B8 | Descriptions come out messy | VOICE-42, VOICE-47 |
| B9 | Shipping and changing the trained reader | VOICE-89, VOICE-90 |
| C1 | It can produce a number nobody said | VOICE-08, VOICE-48 |
| C2 | The safety filter can refuse a normal job description | VOICE-09, VOICE-36; Technical Design 7.5 |
| C3 | A long description may not fit | Technical Design 7.5 (no user-facing requirement) |
| C4 | Apple changes the model with iOS | VOICE-65, VOICE-66 |
| C5 | Half-available states | VOICE-09, VOICE-75, SET-02 |
| C6 | Waiting, and lines that change under you | VOICE-03, VOICE-61, VOICE-64 |
| C7 | Same words, different lines | VOICE-46 |
| C8 | Nobody knows which reader is better | VOICE-65 |
| D1 | A wrong number looks like a right one | VOICE-49, VOICE-50, VOICE-54 |
| D2 | You can't see where a line came from | VOICE-56 |
| D3 | One tap throws away minutes of talking | VOICE-59 |
| D4 | Every fix means opening the full line sheet | VOICE-57, VOICE-60 |
| D5 | Typed descriptions are labelled "added by voice" | VOICE-62, EDIT-10 |
| D6 | Talk more has no limits | VOICE-26, VOICE-58 |
| D7 | The draft changes on another device | VOICE-63 |
| E1 | What you said can sync to iCloud | VOICE-72, PRIV-03 |
| E2 | Words in logs | VOICE-73 |
| E3 | Permission wording and the privacy label | VOICE-24, VOICE-74, PRIV-02 |
| E4 | Learning after launch with no analytics | VOICE-88 |
| F1 | Speech differences | VOICE-78 |
| F2 | Largest text, Voice Control, Switch Control | VOICE-80, VOICE-81 |
| F3 | Hands busy, quick start | Requirements 12.13 (not in 2.0) |
| G1 | No quality bar | VOICE-16, VOICE-84, VOICE-85 |
| G2 | Testing speech by hand doesn't scale | VOICE-83; Technical Design 14.3 |
| G3 | Device and iOS matrix | VOICE-86 |

## Technical design sections

| Standalone section | Main Technical Design |
| --- | --- |
| 1 Summary, 2 Goals and design rules, 3 Device tiers, 4 Architecture, 5 Speech capture, 9 Apple model, 12 Data, storage and privacy, 13 Failure handling | 7.5 |
| 6 The tidy step, 7 Yardstick labeller (was reader v0), 8 The basic reader (was reader v1) | 4.9 |
| 10 Verification | 4.10 |
| 11 Voice sheet and Check the lines, 14 Accessibility, small screens and iPad | 9.8 |
| 15 Testing and quality bars, 16 Training pipeline | 14.3 |
| 17 Build variants and rollout | 15.6 |
| 18 Risks, to confirm on a device, sources | 18, 18.1, 18.2 |

## Left out on purpose

| Item | Why |
| --- | --- |
| The standalone documents' status notes and "open decisions" tables | The ten decisions are made; they are in the Requirements decision log (section 28) |
| "Differences from the current project documents" tables | The differences are now the documents |
| A rules-only reader as a release candidate | Decision 2: the trained reader is the reader from the start; the rule labeller is a yardstick and emergency fallback (VOICE-90) |
