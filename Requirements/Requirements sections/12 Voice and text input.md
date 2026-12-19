## 12. Voice and text input

Describe the job is the lead feature. The user says, or types, what they did on a job. The app turns it into line items, the user checks them, and only then are they added to the estimate or invoice. v1's version was buggy mostly because the model returned prices as unchecked text; 2.0 puts the app's own reader on every device, checks every number against the words, and keeps a path forward in every situation.

The requirements in this section were merged in 1.24 from the standalone Describe the job requirements, with the ten product decisions made on December 13, 2026 (section 28). Numbers VOICE-01 to VOICE-19 keep their earlier topics; VOICE-10, VOICE-11, VOICE-13 and VOICE-18 are retired (their content is in VOICE-09, VOICE-12 and VOICE-15); VOICE-20 onward are new.

**Principles**

- It works on every supported device, offline.
- A line never shows a number the user did not say.
- Nothing the user says is lost.
- Nothing is added to a document until the user says so.
- The app never blames the user for a limit of the phone or the software.

**Terms used in this section**

| Term | Meaning |
| --- | --- |
| Description | What the user said or typed in one go |
| Round | One description. Talk more starts another round. |
| What you said | The card on Check the Lines that shows the description |
| Staged line | A line shown on Check the Lines, not yet in the document |
| Reader | The part of the app that turns a description into lines |
| Basic reader | The app's own reader, present on every device: a small trained word-labelling model with the app's number reader and line builder (VOICE-90) |
| Apple model | Apple's on-device language model, on devices with Apple Intelligence |
| Missing value | A quantity, hours or price that was not said |
| Doubtful number | A number that was said but may have been heard or read wrongly |

### 12.1 Devices

Every device that runs the app gets Describe the job with the same screens. What differs is behind the scenes.

| Device situation | Typical devices | Can talk | Can type | Lines made by |
| --- | --- | --- | --- | --- |
| Older hardware | iPhone 11 family, SE 2nd generation, older iPads | Yes | Yes | Basic reader |
| Newer, without Apple Intelligence | iPhone 12 to 15 (non-Pro), SE 3rd generation, many iPads | Yes | Yes | Basic reader |
| Apple Intelligence off or not ready | iPhone 15 Pro and later | Yes | Yes | Basic reader |
| Apple Intelligence ready | iPhone 15 Pro and later, recent iPads | Yes | Yes | Basic reader, with the Apple model as a checked second opinion |
| Microphone not allowed | Any | No | Yes | As above for the device |

#### VOICE-05 · Voice on every supported device

**Priority:** Must

Talking works on every iPhone and iPad that runs iOS 26, including the iPhone 11 family and SE 2nd generation. The app uses whichever on-device speech engine the device supports and never tells the user their device is too old.

**Acceptance**

- [ ] On an iPhone 11 or SE 2nd generation, tapping Describe the Job starts listening and words appear.
- [ ] The listening screen looks and reads the same on an iPhone 11 and an iPhone 16.

#### VOICE-12 · The basic reader is on every device

**Priority:** Must

Every device turns descriptions into lines with the basic reader, with no Apple Intelligence and no connection. The basic reader must meet the quality bars in 12.12 by itself.

**Acceptance**

- [ ] On an iPhone 13 in airplane mode, a spoken description produces lines.

#### VOICE-20 · Same flow everywhere

**Priority:** Must

The steps, screens and wording are the same on every device. No screen in the flow mentions the device's capabilities.

**Acceptance**

- [ ] The same description typed on an iPhone 11 and an iPhone 13 gives the same lines.

#### VOICE-21 · Works offline

**Priority:** Must

After voice has been prepared once (VOICE-25), talking, typing and making lines all work with no connection.

**Acceptance**

- [ ] In airplane mode, a full round from Describe the job to Add n lines completes.

#### VOICE-22 · English at launch

**Priority:** Must

Voice supports English in the device's region: United States, Canada, United Kingdom, Australia and India. Typed descriptions are read as English on every device in 2.0, and the app's own text is in English whatever the device's language (L10N-04). On a device set to another language, the sheet opens in typing with one line: This language isn't supported for voice yet. You can type instead.

**Acceptance**

- [ ] A device set to English (UK) can talk.
- [ ] A device set to Spanish opens typing with the message.

### 12.2 Starting, listening and typing

#### VOICE-01 · Entry point

**Priority:** Must

A Describe the Job button with a microphone symbol sits beside Preview at the bottom of every draft editor. It is always shown and is not behind a setting. On iPad it sits in the same place, at the bottom of the document pane beside Preview, and Shift-Command-D opens it.

**Acceptance**

- [ ] A fresh install shows the button in every draft editor.

#### VOICE-23 · Hint

**Priority:** Must

The sheet shows the hint: For example, 6 hours at $85 an hour, plus $240 for lumber.

**Acceptance**

- [ ] The hint shows before the first word is spoken or typed.

#### VOICE-24 · Microphone permission

**Priority:** Must

The app asks for the microphone the first time Describe the Job is tapped, with the text: Out Loud Invoicing listens only while you describe a job, to turn what you say into line items. Audio isn't saved or sent anywhere. If access is denied or restricted, the sheet opens in typing with a link to Settings.

**Acceptance**

- [ ] With access denied, tapping the button shows the text box with the keyboard up and the Settings link.

#### VOICE-02 · Listening screen

**Priority:** Must

Listening starts when the sheet opens. Words appear large as they are heard; words still being worked out are gray. Hours, quantities and prices the app has understood are highlighted in the blue tint. A waveform and a timer show the microphone is working. The words grow to about six lines, then end with an ellipsis and Show All. Actions: Cancel, Type Instead and Done Talking.

**Acceptance**

- [ ] Speaking shows text within about one second of each phrase.
- [ ] Saying six hours at 85 highlights six hours and $85.

#### VOICE-25 · Getting voice ready

**Priority:** Must

The speech download the phone needs starts the first time a draft editor opens, not when the button is tapped. If it is still downloading when the sheet opens, the sheet shows Getting voice ready with progress, and Type Instead works. If it cannot download (offline or no storage), one line says why, typing is offered, and the app tries again the next time an editor opens.

**Acceptance**

- [ ] On a new install with a connection, voice is ready by the time the button is first tapped in normal use.
- [ ] On a new install in airplane mode, the sheet explains and offers typing.

#### VOICE-17 · Lines build while talking

**Priority:** Must

A Line items so far tray under the words shows lines as the basic reader finds them, with a running amount. The lines in the tray are the same lines Check the Lines opens with (VOICE-03).

**Acceptance**

- [ ] Saying six hours at 85 to rebuild the treads shows a $510.00 line in the tray before Done Talking.
- [ ] The lines on Check the Lines match the tray at the moment Done Talking was tapped.

#### VOICE-26 · Three-minute rounds

**Priority:** Must

A round lasts up to 3 minutes. From 2:30 a line under the waveform counts down. At 3:00 listening stops and Check the Lines opens with everything said. Talk more starts another round.

**Acceptance**

- [ ] At 2:30 the countdown shows; at 3:00 Check the Lines opens with every word kept.

#### VOICE-27 · Interruptions

**Priority:** Must

If listening is interrupted by a call, by leaving the app, or by another app taking the microphone, it stops, keeps the words and opens Check the Lines with a note saying why, and Talk more.

**Acceptance**

- [ ] A phone call while listening leads to Check the Lines with the words so far and the call note.

#### VOICE-28 · Microphones and other audio

**Priority:** Should

The app listens through whatever microphone iOS has selected, including AirPods, headsets and CarPlay. If the microphone changes mid-round, listening carries on with every word kept. Other audio pauses while listening and resumes after.

**Acceptance**

- [ ] Removing AirPods mid-sentence keeps the words and listening continues on the phone.
- [ ] Music pauses when listening starts and resumes when it stops.

#### VOICE-29 · Silence and noise

**Priority:** Should

After about 10 seconds with no words, the screen shows Didn't catch anything yet and keeps listening. If the sound is too quiet or drowned out for about 5 seconds, it shows Hard to hear you. Move the phone closer, or type instead. Done Talking with no words shows Didn't catch anything, with Try Again and Type Instead; Check the Lines never opens empty.

**Acceptance**

- [ ] Ten seconds of silence shows the first message without stopping.
- [ ] Done Talking after silence shows Try Again and Type Instead.

#### VOICE-30 · Start and stop feedback

**Priority:** Should

A light haptic marks the start and stop of listening. There are no sounds.

**Acceptance**

- [ ] The phone taps once when listening starts and once when it stops.

#### VOICE-04 · Typing instead

**Priority:** Must

Type Instead switches the sheet to a text box with the keyboard up. The typing sheet's buttons are Talk instead, which goes back to listening, and Check the Lines (screen 22). Typed descriptions use the same reader, the same checks and the same Check the Lines as spoken ones. The keyboard's own dictation key is allowed.

**Acceptance**

- [ ] The sentence six hours at 85 and 240 for lumber, typed, gives the same lines as when spoken.

### 12.3 Understanding numbers and words

These rules apply to spoken and typed descriptions alike, on every device.

#### VOICE-31 · Number forms

**Priority:** Must

The app reads numbers however they are said or written.

| Said or written | Read as |
| --- | --- |
| 85, $85, 85 dollars, 85 bucks, eighty five | 85 |
| two twenty five | 225 |
| a hundred and fifty, one fifty | 150 |
| eighty five hundred | 8,500 |
| two grand, 2k | 2,000 |
| 1.5k | 1,500 |
| a buck fifty | 1.50 |
| sixty two fifty | 62.50, marked doubtful |
| twelve fifty | 1,250, marked doubtful (it can also mean 12.50) |
| a dozen, a pair | 12, 2 |

A form with two readings is marked doubtful when the app itself turns the words into the number. When the speech engine has already written the price in digits (for example $62.50) and was not unsure of it, or the user typed digits, the number is taken as written and is not marked for its form. It is still marked when the engine was unsure or it is one of the sound-alike pairs (VOICE-49).

**Acceptance**

- [ ] Each row of the table gives the value shown.
- [ ] Sixty two fifty typed as words gives $62.50 marked Check this number; $62.50 written in digits by the speech engine, or typed, with nothing else in doubt gives $62.50 with no mark (screen 20).
- [ ] Twelve fifty for lumber gives a $1,250.00 line marked Check this number.

#### VOICE-32 · Part hours, part days and minutes

**Priority:** Must

Half an hour is 0.5; an hour and a half is 1.5; a quarter hour is 0.25; three quarters of an hour is 0.75; two and a half days is 2.5. Minutes become hours: 45 minutes is 0.75 hr, 90 minutes is 1.5 hr, 20 minutes is 0.333 hr. On Check the Lines, hours that came from minutes show them: 0.75 hr (45 min).

**Acceptance**

- [ ] 45 minutes patching drywall at 85 gives 0.75 hr and shows (45 min).
- [ ] Two and a half days setting tile at 520 a day gives 2.5 days × $520.00.

#### VOICE-33 · Ranges and vague amounts

**Priority:** Must

A range (two to three hours) or a vague amount (a couple, a few, some) leaves the quantity empty as a missing value. The app does not pick a number.

**Acceptance**

- [ ] Two to three hours at 85 gives a Labor line at $85.00 with no hours, unchecked.

#### VOICE-34 · Corrections

**Priority:** Must

When the user corrects themselves (no wait, actually, I mean, scratch that, make that), the later value replaces the earlier one.

**Acceptance**

- [ ] Paint was 180, no wait, 210 gives one line at $210.00.

#### VOICE-35 · Trade words

**Priority:** Must

Common trade terms are recognized as names, not numbers, and shown in their usual form: 2×4, Sheetrock, PEX, Romex, GFCI, soffit and others on a list kept with the app. The list grows from tester reports.

**Acceptance**

- [ ] 35 two by fours for 500 total gives one $500.00 line described as 35 2×4s, not a quantity of 2 or 4.

#### VOICE-36 · Filler and swearing

**Priority:** Must

Filler words (um, like, so, you know) and profanity never appear in a line's description and never stop a description from being read. They remain in What you said as spoken.

**Acceptance**

- [ ] A description containing profanity produces the same lines as the same description without it.

### 12.4 Turning words into lines

#### VOICE-07 · One line per charge

**Priority:** Must

Each distinct charge becomes one line, in the order spoken. Each line has a description, a category (Labor, Materials or Other), a unit (Hours, Days, Each, Ft, Sq Ft or Flat), a quantity and a price.

**Acceptance**

- [ ] Six hours at 85 to rebuild the treads, four treads at 62.50 each, and about sixty bucks in screws gives three lines totalling $820.00.

#### VOICE-37 · Any word order

**Priority:** Must

A charge is read correctly whether its numbers come before, after or apart from its item, and when it refers back to something just said (four of them, same rate).

**Acceptance**

- [ ] Treads were 62.50, I needed four of them, and labor was six hours, call it 85 an hour gives Treads 4 × $62.50 and Labor 6 hr × $85.00.
- [ ] Swapped the water heater, the unit was 1,150, and four hours to install it gives a $1,150.00 line and a Labor line of 4 hr with no price.

#### VOICE-38 · Rates and totals

**Priority:** Must

A price said per hour, per day, each, per foot or per square foot is a rate with that unit. A price with no such word is a Flat total. A count said with a flat total goes into the description. Prices are never invented, and a total is never divided into a rate.

**Acceptance**

- [ ] 35 hours at 75 an hour gives Labor, Hours, 35 × $75.00.
- [ ] $500 for lumber gives Materials, Flat, $500.00.
- [ ] 35 two by fours for 500 total gives Flat $500.00, not 35 × $14.29.

#### VOICE-39 · Charges with something missing

**Priority:** Must

A rate with no quantity, or a quantity with no price, becomes a line with the missing value empty. The app never guesses it.

**Acceptance**

- [ ] $90 an hour with no hours gives a Labor line at $90.00 with empty hours.
- [ ] Four hours to install it gives a Labor line of 4 hr with an empty price.

#### VOICE-40 · Spoken sums and totals

**Priority:** Must

A sum the user works out aloud for one charge (six hours at 85, so 510) does not become a second line. A total for the whole job (all in, comes to, total) is never a line. If it differs from what the checked lines add up to, Check the Lines says so: You said the total was $1,200. These lines add to $1,150.

**Acceptance**

- [ ] Six hours at 85, so 510 gives one line of $510.00.
- [ ] A spoken total that matches the lines shows no note; one that differs shows the note.

#### VOICE-41 · Categories

**Priority:** Must

A rate in hours or days is Labor. Otherwise: labor, helper and crew words give Labor; fee, permit, rental, dump, disposal, mileage, trip and delivery give Other; everything else is Materials.

**Acceptance**

- [ ] Tile at 520 a day is Labor. Dumpster was 225 is Other. Paint was 210 is Materials.

#### VOICE-42 · Descriptions

**Priority:** Must

A description uses the speaker's own words for the item, without filler, numbers or prices, starting with a capital, up to about 60 characters.

**Acceptance**

- [ ] Um so the dumpster fee was like 225 gives a line described Dumpster fee.

#### VOICE-43 · Other units

**Priority:** Must

Units outside the six (yards, gallons, bags, miles and so on) are read as Each, with the unit kept in the description.

**Acceptance**

- [ ] Three yards of mulch at 40 a yard gives Each, 3 × $40.00, described Mulch, yards.

#### VOICE-44 · Things that are not lines

**Priority:** Must

| Said | What happens |
| --- | --- |
| Plus tax | No line. A one-time note says tax is set in Settings. |
| Ten percent off, knock 50 off | A description-only line that starts unchecked, so nothing is silently dropped |
| They paid 500 down | A description-only line that starts unchecked |
| It's for Dana at 31 Harbor View | No line. The words stay in What you said. |
| Price includes haul-away | No line. The words stay in What you said. |

**Acceptance**

- [ ] 240 for lumber plus tax gives one $240.00 line and no tax line.
- [ ] They paid 500 down gives an unchecked line with no amount.

#### VOICE-45 · Words that made no line

**Priority:** Must

Words the reader could not turn into a line are not made into lines. They stay visible in What you said, without a highlight, so the user can see what was left out.

**Acceptance**

- [ ] The customer was a pain, anyway six hours at 85 gives one line, with the first part shown plain in What you said.

#### VOICE-46 · Same words, same lines

**Priority:** Must

The same description always gives the same lines on the same version of the app.

**Acceptance**

- [ ] Typing one description 20 times gives identical lines each time.

#### VOICE-47 · "And" inside a name

**Priority:** Should

Pairs such as nuts and bolts or screws and hardware stay one line unless each part has its own amount.

**Acceptance**

- [ ] 60 in screws and hardware gives one line.

### 12.5 Number safety

A wrong price on a customer's invoice is the failure users forgive least. These requirements apply to every line, whichever reader made it.

#### VOICE-08 · Numbers must be heard

**Priority:** Must

Every quantity and price on a staged line must be a number that appears in the user's words. A number that does not is cleared and shown as a missing value.

**Acceptance**

- [ ] No staged line ever carries a price or quantity that is absent from What you said.
- [ ] Forcing a reader to return a price that was not said shows that line with No price heard. Tap to add one.

#### VOICE-48 · The app does the arithmetic

**Priority:** Must

A line's amount is always its quantity times its price, worked out by the app. No amount is taken from a reader.

**Acceptance**

- [ ] Every staged amount equals quantity × price to the cent.

#### VOICE-49 · Doubtful numbers are marked

**Priority:** Must

A number is doubtful when the phone was unsure it heard it, when it is one of the sound-alike pairs (13 and 30, 14 and 40, 15 and 50, 16 and 60, 17 and 70, 18 and 80, 19 and 90), when the app converted it from words that have two readings (VOICE-31), when two readers disagree on it, or when a spoken sum does not match it. The line stays checked and counted, the number is underlined in ochre, and Check this number shows under the line. On the editor page the line's rounded row has the ochre outline and pale ochre fill of an unfinished line (VAL-04) until the number is confirmed (VOICE-50): ochre words on a line always come with them (owner, December 18).

**Acceptance**

- [ ] Fifteen hours at 85 shows the hours underlined with Check this number.
- [ ] Six hours at 85, so 500 shows Check this number on the line.
- [ ] On the editor page a line marked Check this number has the ochre outline and fill; confirming the number returns it to the gray hairline and white.

#### VOICE-50 · Fixing a doubtful number

**Priority:** Must

Tapping an underlined number opens the number pad on that field. Confirming or changing the value removes the mark.

**Acceptance**

- [ ] Tapping the underlined number, then Done without changing it, removes Check this number.

#### VOICE-51 · A number is used once

**Priority:** Must

A number said once supplies one value on one line. It is not reused on another line unless the user referred back to it (same rate).

**Acceptance**

- [ ] Six hours at 85 and two hours for cleanup gives a second line with 2 hr and no price, not $85.00.

#### VOICE-52 · No silent zero

**Priority:** Must

No line shows $0.00 because a value could not be read. An unreadable value is a missing value.

**Acceptance**

- [ ] A line whose price fails to read shows a dash for its amount, not $0.00.

### 12.6 Check the Lines

#### VOICE-03 · Lines at once

**Priority:** Must

Done Talking (or Check the Lines, when typing; screen 22) opens Check the Lines with the basic reader's lines within 1 second, on every device. The screen shows the What you said card with an Edit button, the staged lines, the amount they add to the document, Talk more and Add n lines. Nothing changes in the document until Add n lines.

**Acceptance**

- [ ] On an iPhone 11, lines show within 1 second of Done Talking.
- [ ] Cancel at any point leaves the document unchanged.

#### VOICE-53 · What you said

**Priority:** Must

The card shows the description with understood numbers highlighted. It grows to about five lines of text; beyond that it shows five lines and Show All, which expands it in place. Edit lets the user change the words; the lines for that round are then made again.

**Acceptance**

- [ ] Editing two twenty five to 225 changes the resulting line's price.
- [ ] A description longer than five lines shows Show All, with the first staged line still visible.

#### VOICE-54 · Line states

**Priority:** Must

| State | Looks like | Starts | Counted in the amount |
| --- | --- | --- | --- |
| Complete | Detail in gray (Labor · 6 hr × $85.00) | Checked | Yes |
| Doubtful number | Number underlined in ochre; Check this number under the line | Checked | Yes |
| Missing value | Problem in red (No price heard. Tap to add one.); a dash for the amount | Unchecked | No |
| Not a line (discount, deposit) | Description only | Unchecked | No |
| Left out by the user | Empty circle; text and amount dimmed | Unchecked | No |

**Acceptance**

- [ ] A line with no price starts unchecked, shows the red detail and is not counted.
- [ ] Adding a price to it in the line sheet checks it and adds its amount.

#### VOICE-55 · Choosing lines

**Priority:** Must

Tapping a line's circle (a 44-point target) includes or leaves it out. Tapping elsewhere on the line opens it in the line sheet. While any line is left out, Check all shows and checks every line. With no line checked, the button reads Add lines and is disabled. The app asks no questions.

**Acceptance**

- [ ] Unticking one of three lines changes the button to Add 2 lines and lowers the amount.
- [ ] With every line left out, Add lines cannot be tapped.

#### VOICE-56 · Where a line came from

**Priority:** Should

Tapping a line highlights the words it came from in What you said. Tapping highlighted words selects their line.

**Acceptance**

- [ ] Tapping the Labor line highlights labor was six hours, call it 85 an hour.

#### VOICE-57 · Quick changes

**Priority:** Should

Tapping a line's detail offers category and unit in a short menu, without opening the line sheet. Swiping a line offers Delete.

**Acceptance**

- [ ] Changing Materials to Other from the menu updates the detail in place.

#### VOICE-58 · Talk more

**Priority:** Must

Talk more starts a new round and never starts over. The new round's lines are added below the staged ones, checked and tinted. Earlier lines keep their checks and changes. What you said shows earlier rounds as one faded line each and the newest in full; tapping a faded round opens it for editing, and only its lines are made again. Each round lasts up to 3 minutes; there is no fixed number of rounds. At 100 staged lines Talk more is disabled with Add these lines first.

**Acceptance**

- [ ] With 3 lines staged and one left out, Talk more and 3 more lines shows 6 lines and Add 5 lines.
- [ ] Editing the newest round redoes only its lines.

#### VOICE-59 · Cancel asks when lines are staged

**Priority:** Must

With lines staged, Cancel and swiping the sheet down ask once: Discard 4 lines? The lines from your description haven't been added to the estimate. Buttons: Discard and Keep Editing. With nothing staged, they close at once.

**Acceptance**

- [ ] With 4 lines staged, swiping down shows the question; Keep Editing returns with every line intact.

#### VOICE-60 · Many lines

**Priority:** Should

With 20 or more lines the list scrolls, and the amount and Add n lines stay in view.

**Acceptance**

- [ ] With 25 staged lines, Add 25 lines is visible without scrolling.

#### VOICE-61 · One conversion at a time

**Priority:** Must

While lines are being made for a round, Talk more and Edit wait until it finishes.

**Acceptance**

- [ ] Tapping Talk more immediately after Done Talking never loses or duplicates lines.

### 12.7 Adding the lines and Undo

#### VOICE-14 · Adding

**Priority:** Must

Add n lines adds every checked line, from every round, in order, after the lines already on the document. If the document's only line is completely empty, it is replaced. The sheet closes, the page scrolls to the first new line, and Preview never opens by itself. A line added with a missing value is flagged by the editor as any incomplete line is.

**Acceptance**

- [ ] Two added lines appear at the end, with the page scrolled to the first.

#### VOICE-62 · Marking added lines

**Priority:** Must

Added lines are tinted and labelled FROM YOUR DESCRIPTION · CHECK IT, whether the description was spoken or typed, with the note From your description. Tap each line to check it. above them. The tint stays until the user opens the line or confirms the document at Preview. A line that was marked Check this number keeps that mark in the editor until its number is confirmed, with the ochre outline and fill (VOICE-49). The tint draws over the ochre fill until the line is opened or Preview is tapped, so until then such a line shows the blue fill with the ochre outline and note.

**Acceptance**

- [ ] Lines from a typed description carry the same label as lines from a spoken one.
- [ ] A tinted line marked Check this number shows the blue fill with the ochre outline; once opened or after Preview, the ochre fill.

#### VOICE-19 · Undo

**Priority:** Must

After adding, n lines added · Undo shows for about 5 seconds. Undo removes exactly those lines and reopens Check the Lines with the same words, lines and choices. The lines are not made again.

**Acceptance**

- [ ] Undo removes the three added lines and reopens Check the Lines with the same lines ticked.
- [ ] After the message goes, Undo is no longer offered.

#### VOICE-63 · If the draft changed elsewhere

**Priority:** Should

Lines are added to the latest version of the draft. If the draft was finalized or deleted on another device while the sheet was open, the app says so, keeps the staged lines on screen and offers to add them to a new document.

**Acceptance**

- [ ] Finalizing the draft on a second device while lines are staged leads to the note and the offer, with no lines lost.

### 12.8 Apple Intelligence

Apple's on-device model is a second opinion on devices that have it. It never runs alone and is never required.

#### VOICE-06 · Second opinion only

**Priority:** Must

On a device where Apple Intelligence is ready, the Apple model may also read the description after the basic reader's lines are showing. Its lines are subject to every requirement in 12.5 (Number safety).

**Acceptance**

- [ ] With Apple Intelligence on, Check the Lines still opens within 1 second with the basic reader's lines.

#### VOICE-64 · When its lines are shown

**Priority:** Must

If the Apple model's checked lines differ from the lines showing, they replace the list in one step with a quiet Lines updated note, but only within about 5 seconds and only if the user has not yet touched Check the Lines. Otherwise its result is dropped and nothing is said.

**Acceptance**

- [ ] After the user unticks a line, the list never changes by itself.
- [ ] If the model takes longer than about 5 seconds, the list does not change.

#### VOICE-09 · No notices and no blame

**Priority:** Must

No screen in the flow mentions Apple Intelligence: not when it is off, downloading, unsupported or failing. If the model refuses a description, runs out of room or fails, the basic reader's lines stand and the user is not asked to reword or split anything.

**Acceptance**

- [ ] With Apple Intelligence off, Check the Lines shows no message about it.
- [ ] A description the model refuses still shows the basic reader's lines with no error.

#### VOICE-65 · Used only where it is better

**Priority:** Must

The Apple model is used on an iOS version only after it has been measured on that version to make more lines exactly right than the basic reader with no more number errors (12.12). On an iOS version that has not been measured, it is not used.

**Acceptance**

- [ ] On a new iOS version the app has not been tested on, lines come from the basic reader only.

#### VOICE-66 · No dependence on it

**Priority:** Must

2.0 may ship with the Apple model not used at all if the basic reader meets the bars and the model does not beat it.

**Acceptance**

- [ ] Every other requirement in this document passes with Apple Intelligence turned off.

### 12.9 When things go wrong

#### VOICE-67 · Nothing said is lost

**Priority:** Must

No failure loses the user's words: not a call, leaving the app, the 3-minute limit, a crash, a force-quit, low memory or a failed reader.

**Acceptance**

- [ ] Every row of the table in VOICE-15 ends with the words still available to the user.

#### VOICE-68 · Pick up where you left off

**Priority:** Must

The words are saved on the device every few seconds while listening and whenever Check the Lines changes. If the app is closed or crashes, opening that draft again offers Pick up where you left off, which reopens Check the Lines with the words and lines as they were.

**Acceptance**

- [ ] Force-quitting the app mid-sentence, then reopening the draft, offers to pick up, with the words spoken before the quit.

#### VOICE-15 · What the user sees

**Priority:** Must

| Situation | What the user sees |
| --- | --- |
| Microphone not allowed | Typing, with a link to Settings |
| Language not supported for voice | Typing, with This language isn't supported for voice yet. You can type instead. |
| Voice still downloading | Getting voice ready, with progress; typing available |
| Voice cannot download | One line with the reason; typing available |
| No words for 10 seconds | Didn't catch anything yet |
| Too quiet or too noisy | Hard to hear you. Move the phone closer, or type instead. |
| Done Talking with no words | Didn't catch anything, with Try Again and Type Instead |
| Call, left the app, microphone taken | Check the Lines with a note saying why, and Talk more |
| Time limit | Countdown, then Check the Lines |
| App closed or crashed | Pick up where you left off |
| Reader found no charges | The words pinned above the lines in the editor as a card the user can dismiss |
| Number not said | Missing value on the line |
| Number in doubt | Check this number |
| Spoken total differs | The total note (VOICE-40) |
| Draft changed elsewhere | The note and offer in VOICE-63 |
| Any failure of the Apple model | Nothing |

**Acceptance**

- [ ] Each row can be produced on a device and shows what the table says.

#### VOICE-69 · Messages only when the user can act

**Priority:** Must

A message appears only when the user needs to do something. No message names a model, a framework or an error code.

**Acceptance**

- [ ] No message in the flow contains the words error, model or Apple Intelligence.

### 12.10 Privacy and Settings

#### VOICE-70 · On the device

**Priority:** Must

Speech is turned into words, and words into lines, on the device. In the App Store app, no audio and no words are sent anywhere.

**Acceptance**

- [ ] A full round completes in airplane mode.
- [ ] Network monitoring during a round shows no traffic caused by Describe the job (iCloud sync of the document may still run).

#### VOICE-71 · Audio is never kept

**Priority:** Must

The microphone is on only while the listening screen shows. Audio is never saved.

**Acceptance**

- [ ] The microphone indicator goes off as soon as listening stops.

#### VOICE-72 · The words stay on this device

**Priority:** Must

The user's words and staged lines are kept only on the device they were said on. They do not sync through iCloud and are not in device backups. They are removed once the lines are added and Undo has passed, when the user discards them, when the draft is deleted or finalized, and after 7 days at most. Only the added lines sync, as part of the document.

**Acceptance**

- [ ] With lines staged on an iPhone, the same draft on an iPad shows no words and no staged lines.
- [ ] After adding lines and waiting for Undo to pass, no copy of the words remains on the device.

#### VOICE-73 · Nothing in logs

**Priority:** Must

The user's words and line text never appear in logs, crash reports or diagnostics.

**Acceptance**

- [ ] A crash report produced during a round contains none of the words spoken.

#### VOICE-74 · Disclosures

**Priority:** Must

The microphone prompt uses the text in VOICE-24. If iOS shows a second prompt for speech recognition, its text matches. The App Store privacy label states that no data is collected.

**Acceptance**

- [ ] Each prompt that appears on a clean install has its agreed text.

#### VOICE-75 · Describe the job in Settings

**Priority:** Must

Settings has a Describe the job group that only reports state; the app cannot change it. Values are plain gray text.

| Row | Values |
| --- | --- |
| Microphone | Allowed, or Not allowed with a link to iOS Settings |
| Voice | Ready, Getting ready, or Not available in this language |
| Apple Intelligence | On, Off, Getting ready, or Not on this device |

A footer reads: Describe the job works on every iPhone. Where Apple Intelligence is on, it's used as a second check.

**Acceptance**

- [ ] On an iPhone 13 the Apple Intelligence row reads Not on this device and voice still works.

#### VOICE-76 · No switches

**Priority:** Must

There is no setting to turn Describe the job on or off, to choose a reader, or to choose a speech engine.

**Acceptance**

- [ ] Settings has no toggle in the Describe the job group.

### 12.11 Accessibility and iPad

#### VOICE-77 · Typing is a full path

**Priority:** Must

Anyone who cannot or prefers not to speak gets the same result by typing: the same reader, checks and Check the Lines.

**Acceptance**

- [ ] Every requirement in sections 12.3 to 12.7 passes with typed descriptions.

#### VOICE-78 · When speech isn't working for someone

**Priority:** Should

After two rounds in which no line was found, the listening screen shows once: Having trouble? You can type instead.

**Acceptance**

- [ ] Two rounds with no lines show the suggestion; it does not show again in that sheet.

#### VOICE-79 · VoiceOver

**Priority:** Must

While listening, VoiceOver announces each new line in the tray once and never reads the live words. When listening stops it announces how many lines were found. A doubtful number is read as Check this number, followed by the field and value. Check the Lines opens with focus on its heading.

**Acceptance**

- [ ] With VoiceOver on, saying two charges announces two lines and no running words.

#### VOICE-80 · Largest text and small screens

**Priority:** Must

At the largest text sizes and on the smallest supported screen, the live words scroll, the tray shrinks to a count with the amount, and Done Talking stays in view. On Check the Lines the amount and Add n lines stay in view.

**Acceptance**

- [ ] On an iPhone SE at the largest accessibility size, Done Talking and Add n lines are visible without scrolling.

#### VOICE-81 · Voice Control and Switch Control

**Priority:** Should

Every action has a unique spoken name and can be reached without touch.

**Acceptance**

- [ ] Voice Control can activate Done Talking, Type Instead, Cancel, Talk more and Add n lines by name.

#### VOICE-82 · iPad

**Priority:** Must

On iPad the sheet is a centered form sheet over the list and document. With a keyboard, Shift-Command-D opens it, Return means Done Talking while listening, and Escape means Cancel, with the same discard question (VOICE-59).

**Acceptance**

- [ ] On iPad, Escape with lines staged shows Discard n lines?

### 12.12 Quality bars and test builds

The figures here are proposed starting points and have not been measured.

#### VOICE-83 · Graded on real descriptions

**Priority:** Must

Quality is measured on a set of at least 200 real descriptions from real users, each with the correct lines written by hand, as text and as recordings in a quiet room, in a vehicle and on a job site with tools running. The descriptions come from working business owners, not from the team: 10 to 20 people in different trades and services are asked to record voice memos of real jobs outside the app, with written consent, before outside testers have Describe the job; tester reports (VOICE-88) add to the set from round V0 onward. The steps, the consent wording and how the files are kept are in Design/Describe the job real test set plan.md. Examples written or generated by the team are never used to grade, and the real set is never used to train a reader.

**Acceptance**

- [ ] The set exists, has at least 200 descriptions and three recording conditions, and is refreshed each test round.

#### VOICE-84 · Reader bars

**Priority:** Must

| Measure | Bar |
| --- | --- |
| Lines exactly right (category, unit, quantity, price, sensible description) | 85% or more |
| Quantities and prices right where said | 97% or more |
| Invented or divided prices | None |
| Wrong number shown without Check this number | Fewer than 1 in 100 lines |

The bars apply to whichever reader ships on each kind of device in 12.1.

**Acceptance**

- [ ] The scoring run on the real set meets every bar on each kind of device.

#### VOICE-85 · Speech bars

**Priority:** Must

| Measure | Quiet room | Vehicle | Job site |
| --- | --- | --- | --- |
| Words heard right | 95% | 90% | 85% |
| Numbers heard right | 98% | 95% | 92% |

The bars apply to both speech engines, so older devices are held to the same standard.

**Acceptance**

- [ ] The recordings, played through each engine, meet the bars.

#### VOICE-16 · Speed

**Priority:** Must

Words appear within about 1 second of being spoken. Check the Lines shows its first lines within 1 second of Done Talking on the slowest supported device. A second opinion, where used, arrives within about 5 seconds or not at all.

**Acceptance**

- [ ] Both timings hold on an iPhone 11.

#### VOICE-86 · Devices and iOS versions

**Priority:** Must

Every voice build is tested on one device of each kind in 12.1, on iOS 26 and iOS 27, before it goes to testers. Devices with Apple Intelligence are tested with it on, off and downloading.

**Acceptance**

- [ ] A test record exists for each device kind and iOS version for the release build.

#### VOICE-87 · Core test builds leave voice out

**Priority:** Must

The first TestFlight builds do not contain Describe the job: no button, no Settings group, no microphone prompt and no speech download (VOICE-25). The feature is left out of those builds, not hidden. In a core test build the editor's Preview button stays where it will ship, with the space for Describe the job left empty, so nothing moves when the feature arrives. The App Store version includes it.

**Acceptance**

- [ ] A core test build shows no Describe the Job button and never asks for the microphone.

#### VOICE-88 · Send This Description

**Priority:** Must

In TestFlight builds only, Check the Lines ends with Send This Description and the line Test builds only. Sends the words and lines above to the Out Loud Invoicing team. Tapping it opens a message the tester sends themselves, containing the words, the lines the reader made, the lines after the tester's changes, and the device and build. Nothing is sent without that tap. It is not in the App Store app. If Mail is not set up on the device, the same content opens in the share sheet instead. Reports are used only to improve the reader: names and addresses are replaced before a report becomes a test case, and the original messages are deleted after 90 days. The tester notes and the privacy policy say so.

**Acceptance**

- [ ] The App Store build has no Send This Description.
- [ ] In a test build, nothing leaves the device unless the tester sends the message.

#### VOICE-89 · Build label

**Priority:** Should

In TestFlight builds, Settings › About › Version shows Core test or Full test after the build number, and full test builds show the reader's version in the Describe the job group. The App Store build shows the version and build number only.

**Acceptance**

- [ ] A full test build reads 2.0 (n) · Full test.

#### VOICE-92 · Reset Test Data

**Priority:** Should

A tester tool, not a user feature. In test builds that carry the tester tools, Settings › About has a Reset Test Data row, offered only while storage is Only on This Device. It asks first, in the standard confirmation, naming the count and the device: Erase all 12 documents on this iPhone? (Erase 1 document on this iPhone? for one), with the message Numbering starts again at 0001. Your business details and settings stay. and the buttons Erase Documents and Cancel. Confirming removes every document in every state, including Recently Deleted, forgets the remembered numbers (NUM-06) and sets both Next Numbers to 1. The company details, logo, template, prefixes and other settings stay. It also clears the device-only file of Describe the job words (VOICE-72). It is never in the App Store build. (owner, December 18; Numbering; https://claude.ai/artifact/KvUH6P1naUag2AzhsAPL8T.)

**Acceptance**

- [ ] The App Store build has no Reset Test Data.
- [ ] After Erase Documents the list is empty, the business details are unchanged, and the first invoice finalized is INV-0001.
- [ ] Cancel changes nothing.

#### VOICE-90 · Building the basic reader

**Priority:** Must

The basic reader is a small word-labelling model trained for this job, together with the app's own number reader and line builder. It is the reader from the first voice round; no rules-only reader is planned for release. It is trained on examples generated for the purpose, written the way the device's speech engines write (from real transcripts collected in round V0), and it is graded only on the real set (VOICE-83). A simple rule-based labeller is kept in the code as a yardstick for scoring and as an emergency fallback; it becomes the shipping reader only by an explicit decision. Whatever is trained ships inside the app, runs on every device and changes only with an app update.

**Acceptance**

- [ ] The notes for each test round state the reader's version and its scores on the real set, beside the yardstick's.
- [ ] The trained reader scores higher than the yardstick on the real set before outside testers receive it.
- [ ] No reader or word list is downloaded or changed outside an app update.

#### VOICE-91 · Test rounds and launch

**Priority:** Must

The App Store release of 2.0 includes Describe the job in full; it is never added in a later update. Testing runs in two waves in TestFlight: core builds without voice first (VOICE-87), then full builds. Voice is tested in rounds, and a round ends when its condition is met, not on a date.

| Round | In the build | Testers | Ends when |
| --- | --- | --- | --- |
| V0 · Collect | Listening on both speech engines, Check the Lines, Send This Description; the yardstick labeller only | Internal, on at least three kinds of iPhone | About 50 real transcripts are collected, the real set is started, and no path loses words |
| V1 · Trained reader | The trained basic reader (VOICE-90) | Internal | It meets the reader bars (VOICE-84) on the real set; otherwise it is retrained and the round repeats |
| V2 · Apple model | The Apple model as a second opinion on eligible devices | Internal, with Apple Intelligence | It qualifies under VOICE-65 and is kept, or it does not and stays off |
| V3 · Outside testers | The winning setup, on testers' real jobs | 5 to 15 outside testers | The bars hold on real descriptions for two weeks |
| RC · Release candidate | The App Store build itself, with the tester tools left out | Every tester | One week with no new blocking problem; that exact build is submitted |

If the Apple model does not qualify, the app launches with the basic reader alone. If the basic reader does not meet the bars, the launch waits; Describe the job is not removed to keep a date.

**Acceptance**

- [ ] The build submitted to the App Store contains Describe the job and met VOICE-84, VOICE-85 and VOICE-16 in round V3.
- [ ] Outside testers receive a full build only after round V1 has ended.
- [ ] The build submitted to the App Store is the release-candidate build testers used, not a new one.

### 12.13 Not in 2.0

| Item | Priority | Note |
| --- | --- | --- |
| Filling the customer, address or notes from voice | Later | The words stay in What you said |
| Discount and deposit lines | Later | Kept as unchecked description lines (VOICE-44) |
| Languages other than English | Later | Spanish is the first candidate |
| Split and merge lines on Check the Lines | Later | Talk more and the line sheet cover it |
| Saying "done" to finish | Later | Risks cutting people off mid-sentence |
| Starting a description from the Action button or a Shortcut | Later |  |
| A cloud model | Later | 2.0 is fully on-device |
| Collecting descriptions from the App Store app | Later | Would change the privacy label |

---

