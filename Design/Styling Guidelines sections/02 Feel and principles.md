## 2. Feel and principles

### The document is the product

Out Loud Invoicing is a mobile-first, document-focused invoicing app. Every design decision serves the documents themselves:

- The Documents list is a good place to land. Its page thumbnails, drawn from the real documents, are a signature of the app and should always look like real paper (section 4.2).
- What the user is owed is shown from their documents at the top of that list, quietly and never dominating it (section 9).
- The editor looks like the document. The user edits on the page the customer will see, never on a form that only becomes a document later. Screen 14 is the reference:

  ![Screen 14: the estimate editor looks like the finished document](../../Golden%20Screens/iPhone/Light%20mode/14%20Estimate%20editor.png)

- Documents leave through the iPhone's own share sheet, by email, text or whatever the user already uses. The app never builds its own sending flow.
- There is no customer database to look after and no data entry that a document doesn't need.

Describe the job is the modern edge and the feature that opens the app beyond the trades. It must be the easiest, most comfortable screen in the app for anyone: plain words, large type, clear feedback and nothing to learn first. The current Describe the job golden screens (19 to 23, 19b, 20b) set that bar. Copy and examples stay general enough for any small business, not only tradespeople.

The name is Out Loud Invoicing. The full name is used everywhere, including the Home Screen, iOS Settings and the app's own text; the short form "Out Loud" is never used alone.

### 2.1 The feel in one line

Calm at a glance, quick in the hand. An Out Loud Invoicing screen looks uncluttered the moment it opens, and the work gets done in very few taps. Speed comes from removing steps, never from cramming more onto the screen.

### 2.2 Personality

Out Loud Invoicing should feel like a good tool: sturdy, plain and trustworthy, with a warm, human voice. Each pair below names the quality and the version of it that goes too far.

| Out Loud Invoicing is | But not | In practice |
| --- | --- | --- |
| Sturdy | Heavy | Solid type, clear edges, generous targets. No thick borders, dark slabs or industrial clichés (diamond plate, stencil fonts, caution tape). |
| Calm | Empty | Room to breathe, one focal point per screen. Still shows enough documents to be useful (section 2.5). |
| Fast | Rushed | Fewer taps, smart defaults, autosave. Never hides confirmation for things that cost money or cannot be undone. |
| Warm | Cute | Plain, kind words and human sample data. No mascots, jokes, emoji or celebration animations. |
| Plain | Bland | Simple words and layouts, with real craft in the details: aligned numbers, the total band, a well-set PDF. |
| Confident | Loud | Big, clear numbers where money matters (Owed to you, Amount due). Everything else stays quiet. |

### 2.3 Resolving the tensions

| Tension | How Out Loud Invoicing resolves it |
| --- | --- |
| Calm and uncluttered vs fast and no-nonsense | Calm is the look; fast is the flow. Screens stay spacious, and speed comes from fewer steps: one-tap Mark Paid on the invoice, + Another line, Describe the Job, Start Invoice from Estimate in the row menu. |
| Older, less technical users vs fast power users | Every action is visible and labeled for the first user, and has a shortcut for the second. Swipe actions, long-press menus and keyboard shortcuts always duplicate a visible button or menu item; nothing is gesture-only. |
| Warm vs professional | Warmth lives in the words and the sample data, never in decoration. The PDF stays strictly professional. |
| Distinctive vs native | Native for every control; distinctive only in the documents themselves (thumbnails, the page, the total band) and the big money numbers. |

### 2.4 Reference apps

Borrow the named quality, not the look as a whole.

| App | Borrow | Do not borrow |
| --- | --- | --- |
| Adobe Scan | Documents as physical objects: real page thumbnails with a paper shadow, the document filling attention, a list that reads like a stack of paperwork. | Its blue-heavy chrome and upsell banners. |
| Apple Wallet | One confident number per object (the balance), large and immediately readable; the card or document as the hero; very few words. | The stacked-card animation and glossy card art. |
| Apple Weather | Glanceable hierarchy: the one number that matters first and biggest, then a short plain-language line, then details. | Animated backgrounds, gradients and full-bleed imagery. |
| Apple Notes and Reminders (baseline) | Native controls behaving exactly as expected, which is what makes an app feel easy to older users. | Nothing to avoid; this is the floor, not the ceiling. |

### 2.5 Measurable targets

These make "clean, easy, accessible" checkable. A screen that misses one is not finished.

| Area | Target |
| --- | --- |
| Glanceability | The most important number on a screen (Owed to you, Amount due, Estimate total) is the largest number on it and readable in under 2 seconds. |
| Density | At default text size, at least 5 document rows visible on a standard iPhone (the larger Adobe Scan style thumbnails trade one row for recognizable pages); at the largest accessibility size, the amount and status of each row are still fully visible (the row grows, nothing truncates the amount). |
| Color | At most two non-neutral colors visible at once besides status words: action blue plus one status color is the norm. |
| Actions | Usually one filled primary button per screen; avoid a second where appropriate. The line sheet covers Preview while it is open, so its filled Add Another Line and filled checkmark (once the line is complete) are that moment's primary actions, not a second one beside Preview. Other actions are outlined or text buttons, toolbar symbols or menu items. A document screen may pair its filled main action with an outlined Share of equal width beside it (Mark Paid · Share, Start Invoice · Share); the pair stacks at large text sizes. An outlined button is never the only main action, and the filled button is never demoted to an outline while something else shows: the Finalized card (check mark in paid green, headline, secondary line) has no button, so the screen under it keeps its one filled button. |
| Type | At most three text styles per screen region; amounts use tabular figures and right alignment. |
| Taps | Start Invoice from Estimate: 2 taps from the list. Mark Paid: 1 tap on the invoice, 2 from the list (long-press menu). Share a finished document: 1 tap from the list. New Estimate to typing the first line: 3 taps (New, New Estimate, Add Line Item). Add another line: 1 tap (Add Another Line). |
| One hand | Primary actions sit in the bottom half of the screen within thumb reach: New, Describe the Job, Preview, Done, Add Another Line, Done Talking, and the list's Top bubble. |
| Targets | At least 44 by 44 pt everywhere. Primary buttons in the content and line-sheet fields are at least 52 pt tall. Buttons in system bars are the size iOS gives them; the editor's and Preview's pinned main buttons are at least 52 pt tall and fill the bar. |
| Sunlight | Body text and amounts meet 7:1 contrast against their background (WCAG AAA) in the content; everything else at least 4.5:1. Status is never color alone. Text on system glass is the system's to keep legible. |
| Words | Button labels short enough to fit on one line at the default text size. One-line empty states. No paragraph of instructions on any working screen. |
| Interruptions | Leaving the app mid-edit loses nothing: autosave within a second, the same screen and line on return. |
| First use | From first launch to a previewed estimate in under two minutes without reading anything, with the business step of setup skipped. |

### 2.6 Designing for the hardest users

| User | What they need | How Out Loud Invoicing provides it |
| --- | --- | --- |
| Older, less technical | Obvious labels, few choices, nothing hidden, reassurance that nothing is lost | Text labels on actions, native controls, no gesture-only actions, autosave, plain confirmations that say what will happen, large text supported everywhere |
| On a job site | Gloves, bright sun, one hand, constant interruptions, poor signal | Large targets, 7:1 contrast, bottom-half actions, voice entry, autosave, full offline use |
| Fast power user | Many documents a week, minimal friction | Row menus, Add Another Line, Return to move on, keyboard shortcuts on iPad, Start Invoice from Estimate in one step, voice for whole jobs |

### 2.7 Principles

- Native first. Search, sharing, text fields, menus and navigation behave exactly as an iPhone user expects. Spend design effort on what a contractor looks at all day: documents, line items and totals.
- The document is the product. Customer names, job details, work descriptions and amounts get the best space on every screen and every page.
- One distinctive idea: the total band. A warm gray (Stone, #ECEAE6) band holds the total on every document. It appears on the PDF, in the in-app preview, on the editor page and in document thumbnails, and nowhere else. Documents are otherwise plain black on white, so they look like ordinary business paperwork and not like an app. (Until 0.19 this was a thin blue "chambray rule" above a pale blue band.)
- Quiet by default. Color, weight and motion are spent only where they carry meaning: an action, a total, a status that needs attention.
- Plainspoken. The app talks the way someone would explain the job to a customer, not like a marketing page.

### 2.8 Review checklist

Run on every screen before it is accepted, by a person or an agent, on a device.

| Test | Pass when |
| --- | --- |
| Five-second test | Someone seeing the screen for five seconds can say what it is for and point to the most important number. |
| Squint test | Squinting, the eye lands first on the document or the money, not on a button, banner or color. |
| One-thumb test | Every frequent action is reachable with the thumb of the hand holding the phone. |
| Sunlight test | At full brightness in grayscale (Accessibility > Color Filters), everything is still readable and every status still distinguishable by its word. Checked again with Reduce Transparency, with Increase Contrast, and with Liquid Glass set to Tinted in the Settings app: every bar button is still readable. |
| Largest-text test | At the largest accessibility text size, no amount, status or button label is cut off. |
| VoiceOver test | The main task on the screen can be completed with VoiceOver alone. |
| Plain-words test | Every label is something a carpenter would say out loud to a customer. |
| AI-tells scan | None of the patterns in section 11 appear in the content: gradients, glass or blur on cards and rows, pills everywhere, nested cards, sparkles, eyebrow labels, hype words, decorative motion. System bars and their buttons are glass and are not part of this scan. |
| Golden-screen check | The screen matches the spacing, type and color of the golden screens on the design canvas. |

> **Note:** Golden screens for every screen in the app (01 to 46, numbered in the order a user moves through the app), a color and type key, and a do/don't mood board are saved as images in Golden Screens/iPhone/Light mode/ in the repository; their editable source is the the design canvas, where each screen carries the same number. When a written rule and a golden screen disagree, raise it; do not guess. The one case that needs no question: a bar, sheet, menu, alert or keyboard is drawn as iOS draws it.

---

