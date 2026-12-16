# Out Loud Invoicing: go live and go to market plan

_Version 0.4 · December 16, 2026 · includes the owner's decisions of December 13 and December 16 (section 13) and the Acknowledgements checks of December 15 (section 4). It gathers what the Requirements, Technical Design, Styling Guidelines, handoff note, owner's list, monetization plan and saved website copy already say about launch, and adds the marketing side, which none of them covers._

## Summary

- **What launches:** Out Loud Invoicing 2.0 for iPhone, iPad and iPhone Duo. Free, no purchases, United States only, English (PLAT-06).
- **Who it is for:** small business owners and sole proprietors who write estimates and invoices on a phone. There is a light lean toward tradespeople, and no market is ruled out.
- **The one message:** describe the job, check the lines, send the document.
- **How it goes live:** five gates in order: build the core app, core beta, Describe the job rounds, release candidate, App Store with a phased release. Describe the job must meet its quality bars or the launch waits (VOICE-91).
- **How people hear about it:** App Store search first, then short demonstration videos and small-business communities, with testers as the first reviewers. No paid advertising at the start; a marketing budget may come later, amount not set.
- **What blocks the start:** twelve tasks only the owner can do, led by the Apple Developer account and the bundle ID. They are listed in section 4.
- **No dates yet.** The Xcode project does not exist (milestone M0). Set dates after M2, when the pace is known.

Marketing targets in this plan are illustrations to steer by, not forecasts.

## 1. What is being launched

| Item | Decision | Where it is recorded |
| --- | --- | --- |
| Product | Estimates and invoices, sent through the share sheet, with who owes what at the top of the list. Describe the job is the lead feature. | Requirements sections 1 and 2 |
| Devices | iPhone, iPad, iPhone Duo; iOS and iPadOS 26 or later; built with the iOS 27 SDK | PLAT-01, PLAT-02 |
| Price | Free. No purchases, subscriptions or ads. Pricing may come later. | PLAT-06; Monetization plan |
| Countries and language | United States only at launch; English | PLAT-06 |
| Data | On the device and in the user's own private iCloud. No accounts, no servers, no analytics. | SYNC-01, PRIV-01 |
| First public version | 2.0 | Decision log |
| Publisher | Driftwood Studios (seller name to be confirmed on the Apple Developer account) | Owner's list A12 |

## 2. Position and message

### Who it is for

- **Everyone it suits:** small business owners and sole proprietors who bill for their time and materials and want an estimate, an invoice and nothing else. A carpenter, a plumber, a dog groomer, a tutor, a photographer.
- **A light lean toward tradespeople:** examples and pictures use a trade job (the sample job is a stair repair), because that is where the app started. Nothing in the listing, the website or the first marketing says the app is only for trades.
- **Targeting comes later:** marketing aimed at one audience (a trade, a kind of freelancer) can be made later as separate material. The launch material stays general.

### What to say

| | Wording |
| --- | --- |
| One line | Describe the job. Out Loud Invoicing turns it into an estimate or invoice you can check and send. |
| Proof 1: fast | Say what you did, or type it. Hours, rates and materials become line items. You check every line before it goes anywhere. |
| Proof 2: simple | No customer database to keep up, no account to create. One list of documents, with what you are owed at the top. |
| Proof 3: yours | Your documents stay on your iPhone and in your own iCloud. Nothing is sent to us. |
| Estimate to invoice | Price the job first, then start the invoice from that estimate. |

### How it differs from the others

Invoice Simple, Invoice2go and Joist are subscriptions that limit invoices on their cheaper plans and want an account. Out Loud Invoicing is free, has no invoice limit, needs no account, and is the one where you can say the job out loud. It does not take card payments, schedule jobs or manage a team, and the marketing should not suggest it does.

### Rules for every public word

- Always the full name, "Out Loud Invoicing". Never "Out Loud" alone.
- Plain words. No marketing words, no exclamation points, no "AI-powered", no sparkle symbols, no mention of Apple Intelligence.
- Never promise that voice entry is always right. The honest claim is "you check every line".
- Say "free". Never "free forever" (Monetization plan, section 4).
- Say "no account to create". Never promise there will never be an account (Requirements 27.1, owner, December 16).
- Pictures and videos use the sample job only: Brindle Falls Woodworks, Rosa Kettering, Back stair repair, $820.00. Never a real business or customer.

## 3. The path to launch

Each stage has a gate. Nothing moves on until its gate is met.

| Stage | What happens | Who sees the app | Gate to move on |
| --- | --- | --- | --- |
| 1. Build the core app (M0 to M11) | Everything except Describe the job: documents, editor, PDF, lifecycle, settings, sync, iPad and iPhone Duo layouts, quality work | Nobody outside | Scenarios A to D and F to J pass; performance and accessibility targets met |
| 2. Core beta (M12, wave 1) | The production CloudKit schema is deployed, then core test builds go out with Describe the job compiled out | Internal testers, then 5 to 15 outside testers | Testers complete the scenarios; no open problem that loses data |
| 3. Describe the job rounds (M7a to M7c, wave 2) | Rounds V0 to V3: collect real descriptions, train the reader, try the second opinion, then outside testers on real jobs | Internal, then the outside testers | The quality bars hold on real descriptions for two weeks (VOICE-84, VOICE-85, VOICE-91) |
| 4. Release candidate | The exact App Store build goes to every tester through TestFlight | Every tester | One week with no new blocking problem |
| 5. App Store (M13) | That same build is submitted, reviewed and released in phases | Everyone in the United States | Release checklist complete (Technical Design 15.5) |

Three points that are easy to miss:

- **The production CloudKit schema is deployed before the first TestFlight build of any kind.** After that, the schema can only be added to. Testers' documents carry into the released app.
- **TestFlight builds stop working 90 days after upload.** Upload a build at least every two months while testing runs.
- **The first build sent to outside testers goes through Apple's beta review.** Allow time for it, and have the beta description, feedback address and "what to test" notes ready.

## 4. What must be in place, and when

### Before any code is signed (now)

| Task | Owner's list | Why now |
| --- | --- | --- |
| Apple Developer account under the seller name | A12, E1 | Nothing can be signed or uploaded without it. |
| Final bundle ID and iCloud container name | A12, E1 | The container can never be renamed. |
| Reserve the name "Out Loud Invoicing" in App Store Connect; record the trademark check | A12, E1 | Someone else could take the name. |
| Test devices: an iPhone 11 or SE 2nd generation, an iPhone 13 or 14, an iPhone 15 Pro or later, an iPad with and one without Apple Intelligence, an iPhone Duo; one of each kept on iOS 26 | A13 | The quality bars are measured per device kind. |

### Before the core beta (stage 2)

| Task | Owner's list |
| --- | --- |
| Name the internal testers and the 5 to 15 outside testers | E4 |
| Feedback email for TestFlight | E2 |
| Privacy policy and support pages live, even in a first form | F3, E3 |
| A placeholder app icon | F2, E10 |
| The support page address and how people make contact on it (Help and support opens it) | B1, F12 |

### Before the Describe the job rounds (stage 3)

| Task | Owner's list |
| --- | --- |
| Recruit 10 to 20 working owners to record voice memos of real jobs, with the consent wording in the test set plan | A9 |
| Name the mailbox for Send this description | A10 |

### Before submission (stage 5)

| Task | Owner's list |
| --- | --- |
| Final app icon, wordmark and App Store imagery from a designer | F2 |
| App Store name, subtitle, description and keywords approved | F1 |
| App Privacy answers, age rating and Accessibility Nutrition Labels answered in App Store Connect | F5, F6, F7 |
| App Review notes and a review contact | F10 |
| Marketing page live on the Driftwood Studios site, with the short form of the name corrected | F3, C21 |
| Acknowledgements, licence file copyright line: the bundled Arimo-OFL.txt begins "Copyright 2026 The Arimo Project Authors". Compare it with the OFL.txt in the googlefonts/Arimo release that was downloaded; if they differ, replace the bundled file with the original, unchanged | December 15 |
| Acknowledgements, full licence shown: the screen shows the copyright line and the full licence text, not only the one-sentence summary | December 15 |
| Acknowledgements, font files unmodified: Arimo-Regular.ttf and Arimo-Bold.ttf are the release files, version 1.33, not modified or renamed | December 15 |
| Acknowledgements, licence of that release: confirm that version 1.33 is under the SIL Open Font License 1.1, as the Technical Design says (earlier releases were Apache 2.0) | December 15 |
| Acknowledgements, legal glance: a lawyer glances at the Acknowledgements screen and the licence file before submission | December 15 |

## 5. Testers

Testers do three jobs: find problems, supply real descriptions for Describe the job, and become the first reviewers.

- **Who:** people who bill customers for their own work, not friends in software. Aim for a spread: several trades and at least a few other kinds of sole proprietor, with at least two people on older iPhones.
- **Where to find them:** people the owner already knows who run their own work, their crews and suppliers, local small-business and trade Facebook groups, a counter card at a supply house.
- **What they are told:** real jobs are safe to enter, because their documents carry into the released app. Describe the job arrives in a later build.
- **What they are asked:** the tester script from scenarios A to J; in the release-candidate round, the two pricing questions from the Monetization plan; and at launch, to leave an honest App Store review.
- **After launch:** TestFlight stays open for a small group so fixes can be tried on real jobs first.

## 6. The App Store listing

Drafts for the owner to approve. Check every length in App Store Connect, which enforces its own limits.

| Field | Draft |
| --- | --- |
| Name | Out Loud Invoicing |
| Subtitle | Estimates & invoices by voice (chosen December 13. Apple allows 30 characters; with "and" spelled out it is 31, so the "&" is needed.) |
| Category | Business first, Productivity second |
| Keywords | estimate, quote, invoice, billing, small business, self employed, freelance, contractor, handyman, voice, job, pdf |
| Price and countries | Free; United States |
| Promotional text | Describe the job by voice or by typing, check the lines, and send the estimate or invoice from your iPhone. |

### Description, first paragraphs

> Describe the job. Out Loud Invoicing turns what you say, or type, into the lines of an estimate or invoice. You check every line, then send the document from the share sheet.
>
> No account to create and no customer database to keep up. Your documents stay on your iPhone and in your own private iCloud.
>
> Price the job first, then start the invoice from that estimate. The list shows what you are owed, and who is overdue.

### Screenshots

Six pictures for iPhone and a set for iPad, all from the sample job, each with one short plain caption. The golden screens give the order:

| # | Screen | Caption |
| --- | --- | --- |
| 1 | 19 Describe the job, listening | Describe the job |
| 2 | 20 Check the lines | Check every line |
| 3 | 14 Estimate editor | The document is the product |
| 4 | 05 Documents | See what you are owed |
| 5 | 27 Estimate, Start invoice | Estimate first, invoice when it's done |
| 6 | 24 Preview | Send the exact PDF |

Screens 26 and 41b are Apple's own screens and are not used as screenshots. A short app preview video of Describe the job is worth making if time allows, because the feature is easier to show than to explain.

### Review, privacy and accessibility

- **App Review notes:** say that there is no account and no sign-in, that the microphone is used only while describing a job, and how to reach Describe the job (open a draft, tap Describe the job).
- **App Privacy:** the answers must match PRIV-01. No tracking and no data collected.
- **Accessibility Nutrition Labels:** claim only what passed in M11.
- **Age rating:** answer the questionnaire at submission; nothing in the app should raise it.

## 7. Website and support

| Page | State today | Needed |
| --- | --- | --- |
| Out Loud Invoicing page | Written and saved; held back as a draft | Put live at launch, after the three uses of "Out Loud" alone are corrected and the "In development" tag is removed |
| Home and Apps cards | Public now, tagged "Coming soon", with the short form in the text | Correct the name now; change the tag and add the App Store badge at launch |
| Privacy policy | Not written | Live before the core beta; its address goes in the listing |
| Support page | Not written | Live before the core beta; Help and support in the app opens it |

Support is not planned as a staffed inbox. Publicly, whoever answers is "the support team", and no reply time is promised. Three things are still required and are the least that must exist:

- **A support page with a way to reach someone.** Apple requires a support address on every listing, and its reviewers reject pages that give no way to make contact. A contact form or an address on the page is enough. Help and support in the app opens the same page (SET-04).
- **A feedback email for TestFlight.** Apple asks for one before a build can go to outside testers.
- **A contact for App Review.** Entered in App Store Connect; not public.

When someone reports a problem, ask for Share diagnostics from Settings, which holds no customer names, amounts or line text.

## 8. Launch

1. **Submit the release candidate build** with manual release chosen, so approval does not publish it by surprise.
2. **Quiet release first.** Release with phased release on. For the first days tell only the testers, and ask them for reviews. A new listing with a handful of honest reviews does far better than one with none. After launch the app itself asks for a rating, using Apple's own prompt, once a person has finalized a few documents (PLAT-07).
3. **Watch for a week.** Support messages, reviews and crash reports in Xcode. Pause the phased release if a serious problem appears.
4. **Then announce.** Website page live, cards updated, the first videos posted, the first community posts made (section 9).
5. **Keep a fix ready to go.** A 2.0.1 follows the same path: tests, release candidate through TestFlight, submit.

## 9. Getting the word out

No budget is assumed at the start and there is no tracking in the app, so the plan leans on channels that cost time, not money. Material aimed at one audience can be added to any of these channels later.

| Channel | What to do | Why it suits this app | Effort |
| --- | --- | --- | --- |
| **App Store search** | The listing in section 6; revisit keywords monthly using App Store Connect's search terms | People looking for an invoice app search the store first | Low, ongoing |
| **Short demonstration videos** | 20 to 40 seconds: a job described out loud, the lines appearing, the PDF sent. Post to YouTube Shorts, Instagram, Facebook and TikTok | Describe the job is a visual feature; one take shows the whole promise | Medium |
| **Small-business and trade communities** | Facebook groups for local businesses and trades, Reddit communities for small business, freelancers and contractors. Join as the maker, answer questions, post once where rules allow | People who run their own work ask each other which invoice app to use | Medium, ongoing |
| **Testers and word of mouth** | Ask testers for a review and to show one other person | Trust among people who run their own work travels person to person | Low |
| **In person** | A counter card with a QR code at supply houses and lumber yards the owner knows; trade school instructors | Reaches people who never search for software | Low |
| **Apple** | Use Apple's form to tell the App Store editors about the app, stressing iPhone Duo support and the on-device, no-account design | Apple favors apps that support new devices well | Low, uncertain |
| **Small press** | A short note to writers who cover independent iPhone apps and small-business tools | One mention can outdo weeks of posting | Low, uncertain |
| Paid search ads in the App Store | Not at the start. A marketing budget may be set later (amount not decided); try a small test only after the listing converts well | Costs money for each install while the app earns nothing | Later |

Two limits to plan around:

- **The app does not advertise itself.** PDFs carry no "made with" line (PDF-03), so a sent invoice does not spread the name. That is a product choice and this plan keeps it.
- **There is no email list and no pre-order.** Decided December 13: no website sign-up and no App Store pre-order. Interest before launch is gathered only through testers.

To see which channel works without tracking, use App Store Connect's campaign links: a different link for each video, post and card.

## 10. What to measure

Only Apple's own numbers, reviews and support messages are available.

| Measure | Where | Illustrative aim, first 90 days |
| --- | --- | --- |
| Listing views that become downloads | App Store Connect | 3 in 10 or better |
| Downloads | App Store Connect | 1,000 |
| Rating | App Store | 4.5 or better, with 50 ratings |
| People still using it after 30 days | App Store Connect retention | 1 in 5 or better |
| Crashes | Xcode Organizer | Fewer each release |
| Problems that lose data | Support messages | None |

## 11. After launch

| When | What |
| --- | --- |
| Weeks 1 to 4 | Fix what users report (2.0.1). Reply to every review. |
| Each new iOS version | Re-run the iPhone Duo scenario and the Apple Intelligence device checks; the Apple model stays off on a new iOS version until measured (Technical Design 15.7) |
| Month 3 | Review the measures in section 10. Decide on the next countries: other English-speaking ones first. |
| Month 6 | Look at pricing again, using the conditions in the Monetization plan. |
| Later | The Spanish release for Mexico and Latin America, and the deferred features in Requirements 27.1 |

## 12. Risks

| Risk | What reduces it |
| --- | --- |
| Describe the job misses its quality bars and the launch waits | Start collecting real descriptions early (owner task A9). The fallback of shipping the simpler reader needs an explicit decision (VOICE-91). |
| The name is taken or challenged | Reserve it and record the trademark check now. |
| Apple rejects the build | No hidden features (each build variant compiles them in or out); clear review notes; privacy answers that match the app. |
| A sync problem loses a tester's documents | The M1 spike on iCloud sign-out; production schema rules; Export as the user's own copy. |
| Few downloads | Videos that show the feature; testers' reviews in place before announcing; targeted material later. |
| Support takes more time than there is | No reply time is promised; Share diagnostics, phased release, and a small TestFlight group to try fixes first. |
| Competitors' marketing spend | Do not compete on spend. Compete on free, no account, and saying the job out loud. |

## 13. Decisions

### Made by the owner on December 13, 2026

1. The audience is small business owners and sole proprietors in general, with only a light lean toward tradespeople. No market is ruled out; targeted material can come later.
2. The subtitle is "Estimates & invoices by voice".
3. No website sign-up and no App Store pre-order.
4. The app may ask for an App Store rating with Apple's own prompt. Written into the requirements as PLAT-07.
5. No staffed support inbox is planned. Where a name is needed it is "the support team", with no set reply time.
6. A marketing budget may be set later; the amount is not decided.

### Made by the owner on December 16, 2026

1. No sign-in in 2.0; "no account to create" stays a lead message, worded as true today, not as a promise (Sign-in options page, https://claude.ai/artifact/9JWnq4bDAyY8SLjxQCM7xB).
2. Android, if built, is a separate app with its own storage and pricing.
3. Teams is on hold; marketing must not suggest team features (section 2 already says so).

### Still open

1. How the support page lets people make contact: a form or an address (section 7).
2. Which address is the TestFlight feedback email.

## Related documents

- Requirements: `Requirements/Out Loud Invoicing Requirements v2.md` (PLAT-06, VOICE-83 to VOICE-91, section 24 scenarios, section 27)
- Technical design: `Design/Out Loud Invoicing Technical Design v2.md` (sections 15 and 16)
- Styling Guidelines: `Design/Out Loud Invoicing Styling Guidelines.md` (sections 3, 9.1 and 12)
- Owner's list: `Claude outputs/Out Loud Invoicing items waiting for the owner.md`
- Review of gaps: `Claude outputs/Out Loud Invoicing gaps and inconsistencies review.md` (sections E and F)
- Real test set plan: `Design/Describe the job real test set plan.md`
- Monetization plan: `Monetizations Plan/Out Loud Invoicing Monetization Plan.md`
- Saved website copy: the project document "outloud-invoicing-website-page-copy"
