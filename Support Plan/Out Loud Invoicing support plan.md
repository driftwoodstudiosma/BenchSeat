# Out Loud Invoicing support plan

Dec 14, 2026 · @Chris

## The plan in brief

Out Loud Invoicing gets a self-help-first support setup that a solo developer can run in about one hour a week, and that still meets Apple's rules.

- **Answers come first.** The app's Help and Support row opens a support page that leads with short answers to the questions people actually ask.
- **Contact comes last, through one form.** Below the answers, a short contact form. No email address is published, so nothing lands in a private inbox.
- **A separate mailbox.** The form sends to a dedicated support address, on the Driftwood Studios domain, kept apart from personal email.
- **No stated reply time.** The page promises no number of days. Support is handled in one weekly block, not as mail arrives.
- **Problems fixed at the source.** Every repeated question becomes either an FAQ entry or a fix in the app.

## What Apple requires

Apple requires a working way to reach the developer, but not an email address or a reply time.

| Requirement | What it means for this plan | Source |
| --- | --- | --- |
| Guideline 1.5: the app and its Support URL must include an easy way to contact the developer | The support page needs a visible contact method. A form counts. | [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) |
| A support URL that loads the intended page | The support page must be live, on a stable address, before submission. A placeholder or "coming soon" page risks rejection. | [Developer forums, guideline 1.5 rejections](https://developer.apple.com/forums/tags/app-review/?page=6&sortBy=oldest) |
| Support contact easy to find in the app and on the App Store page | Help and Support in Settings › About, plus the support URL in App Store Connect | [Ratings, reviews, and responses](https://developer.apple.com/app-store/ratings-and-reviews/) |
| Guideline 5.6: treat people with respect in review replies and support requests | Applies to every reply | [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) |
| Guideline 5.6.1: review replies target the user's comment, with no personal information, spam or marketing | Rules for replying to App Store reviews | [App Review Guidelines (PDF)](https://developer.apple.com/support/downloads/terms/app-review-guidelines/App-Review-Guidelines-English-UK.pdf) |

Developers whose apps were rejected under guideline 1.5 report reviewers expecting a page used only for the app, with the app's name at the top and a contact method visible without scrolling. That is community advice, not Apple's wording, so the plan follows it to be safe.

## How solo developers handle support

The common pattern among one-person app businesses is the same: answers before the contact button, email kept apart from personal mail, and support treated as product feedback.

| Practice | Who does it | What it shows |
| --- | --- | --- |
| An FAQ shown before the email button | [David Smith](https://www.david-smith.org/blog/2023/03/06/design-notes-30/), solo developer of Widgetsmith and Pedometer++ | Answers in front of the contact button cut his support email sharply; what still arrives is mostly real, unique questions. |
| A separate support address | David Smith, [on his podcast](https://podsearch.david-smith.org/episodes/5214) | Support mixed into a work inbox was "deeply problematic" for him. |
| Support as feedback | [Michael Tsai](https://mjtsai.com/blog/2025/01/31/a-few-words-about-indie-app-business/), quoting indie developer Charlie Monroe | Support mail shows the rough edges; fixing them improves the app and reduces the mail. |
| Self-help first, then a form or email | [Indie Hackers founders](https://www.indiehackers.com/post/start-with-customer-support-that-wont-scale-1636ce7b03) | Start with an FAQ from the questions you get, or your competitors' FAQs; add a form that asks the right troubleshooting questions. |
| No help desk, no live chat | [Plausible Analytics](https://www.indiehackers.com/post/how-do-people-handle-customer-support-at-the-beginning-6030a23ca2), a small software company | A contact page that points to documentation first, then one email address. |

What the market does not do at this size: live chat, phone support, ticketing systems or chatbots. Those suit teams with support staff. For a free app with no accounts, they add cost and an expectation of fast replies.

This app has an advantage most do not: there are no accounts, passwords, payments or servers. The biggest sources of support mail in other apps (sign-in trouble, billing, lost accounts, outages) do not exist here. App Store billing questions, if pricing ever comes, go to Apple.

## The support path

Each step answers most people before they reach the next one.

1. **In the app.** Clear copy and in-place help answer most questions before anyone looks for support (for example, how Describe the Job reads a number, or why a finalized invoice cannot be edited).
2. **Help and Support** (Settings › About) opens the support page in the browser.
3. **The support page** leads with answers: short FAQ entries grouped by task.
4. **Still stuck?** At the bottom, a short contact form. It asks for the problem, the device and an email to reply to, and says how to attach a diagnostics file.
5. **Share Diagnostics** (Settings › About) creates the diagnostics file. The form tells people to use it only when asked, or when reporting something that went wrong.
6. **The weekly support hour.** Messages are read and answered once a week (section 7).
7. **Back to step 1.** Any question that arrives twice becomes an FAQ entry or a change in the app.

App Store reviews are a parallel path: replies go out in the same weekly hour.

## The support page

One page, used only for the app, at https://www.driftwood-studios.com/outloud-invoicing/support/. The address is reserved but the page is not live yet; it must be live, with the form working, before the first outside TestFlight build and before App Store submission. Help and Support in the app and the Support URL in App Store Connect both point to it.

**Layout, top to bottom**

1. The app name as the heading: "Out Loud Invoicing support".
2. FAQ entries, each a question and a two- to four-sentence answer, grouped as below.
3. The contact form, with a plain heading such as "Contact".
4. Links to the privacy policy and the app's App Store page.

**FAQ entries to write before launch** (from what the app's design already shows people will ask)

| Group | Questions |
| --- | --- |
| Getting started | How do I add my business name and logo? · Can I call them quotes instead of estimates? · How do I change the numbers my documents start from? |
| Writing documents | How does Describe the Job work, and does it send my voice anywhere? · Why is a number marked Check this number? · How do I add tax? |
| Sending and getting paid | How do I send an estimate or invoice? · How do I start an invoice from an estimate? · How do I mark an invoice paid? |
| Changing finished documents | Why can't I edit a finished invoice? · What does Replace with New Version do? · What does Void do? · Can I get back something I deleted? |
| Your data | Where are my documents kept? · Why aren't my documents on my other device? · How do I keep a copy (Export)? · What happens if I delete the app? · Can I lock the app with Face ID? |
| Problems | The microphone doesn't work · My PDF won't share · The app says it couldn't open my documents |

About 22 entries. Each answer uses the app's own words for buttons and screens, and the sample job for examples.

## Contact without a public inbox

The form hides the address, keeps support out of private email, and asks for what's needed the first time.

**The mailbox**

- A dedicated address on the Driftwood Studios domain (for example support@driftwood-studios.com), used only for support. Behind the form, visitors never see it; people see it only when you reply, which is why it is on the business domain and not a Gmail. It is never printed on the support page or in the app.
- It can be a separate mailbox, or forwarded to its own folder or label in an existing account, with a filter so it never mixes with personal mail.
- Replies go out from that address, signed "Out Loud Invoicing support team".

**The form**

| Field | Required | Why |
| --- | --- | --- |
| Your email | Yes | To reply |
| What's happening | Yes | A few sentences |
| Topic: How do I… / Something isn't working / Suggestion | Yes | Lets you answer the urgent ones first and batch suggestions |
| iPhone or iPad model and iOS version | No | Often all that's needed |
| A check box: "I've read the answers above" | Yes | Nudges people to the FAQ first |

Under the form: "If something isn't working, open Out Loud Invoicing, go to Settings › About › Share Diagnostics, and email the file when we reply. It contains no customer names, amounts or line items."

**Spam protection:** turn on the site's spam filter (Akismet on WordPress.com) for the form. Do not add a CAPTCHA unless spam gets through.

**Automatic reply:** one short message confirming the message arrived and that the support team will reply, with a link back to the FAQ. No number of days.

**The diagnostics file:** people send it only after a reply asks for it. This keeps unsolicited files out of the mailbox and keeps the App Store privacy answer simple.

## Replies and the weekly routine

No reply time is stated anywhere. Apple does not require one, and an unstated time cannot be missed. Every message still gets a reply, within about a week in practice. A stated time can be added later, once the real volume is known.

**The weekly support hour** (one fixed slot, for example Monday morning)

- [ ] Answer every message in the support mailbox, oldest first; "Something isn't working" before "How do I" before suggestions.
- [ ] Reply to new App Store reviews in App Store Connect: thank people, answer the point, and for a problem point to the support page. Keep replies short, specific and free of marketing.
- [ ] Check crash reports in Xcode Organizer.
- [ ] Note any question asked twice; add or improve an FAQ entry for it, or list it as an app fix.
- [ ] Delete support messages older than 12 months, as the privacy policy promises.

**Saved replies** to write once and reuse: thanks for the suggestion; how to send diagnostics; the answer is in this FAQ entry; known problem, fix coming in an update; we can't help with that (for example, tax advice).

**Exceptions to the weekly rhythm:** in the first two weeks after launch and after each update, check daily. A report that documents were lost is answered the same day.

**What is never offered:** phone support, live chat, social media direct messages as a support channel, or a personal email address.

## Changes to the app and documents

The app needs almost nothing new; the plan mostly fixes what Help and Support and Share Diagnostics point to.

| Where | Change |
| --- | --- |
| Requirements SET-04 | Help and Support opens the support page (already so). Add: Share Diagnostics' footer says to send the file only when the support team asks, through the support page. No email address appears in the app. |
| Requirements VOICE-88 (Send this description) | Test builds only; unchanged. Its mailbox can be the same support address, filtered to its own folder. |
| Technical Design 15.7 | Replace the support line with this plan: support page, contact form, weekly hour, no stated reply time. |
| Privacy policy | Already says support messages are used only to answer, kept up to 12 months, deleted sooner on request. Add one sentence that a diagnostics file is sent only if the user chooses to, and what it holds. |
| Go live plan, section 7 | Point to this plan; mark the support page as needed before the core beta (TestFlight review also wants a contact). |
| Owner's list | B1 and F12 (support inbox and page): replaced by the decisions in section 9. |
| Website | Replace the placeholder support page with the layout in section 5, and turn on the form and its spam filter. |

## Decisions for the owner

- [ ] The support address on the Driftwood Studios domain (decided: domain, not Gmail). It needs the domain's email set up first, which the Apple organization enrollment needs anyway. Choose the exact name, and whether to read it in its own mailbox or forwarded into an existing one with replies sent as the domain address.
- [ ] Support page address: decided, https://www.driftwood-studios.com/outloud-invoicing/support/. Still to do: build the page and its form.
- [ ] The weekly support slot.
- [ ] Whether to keep the "I've read the answers above" check box. It cuts lazy messages but can feel unfriendly; drop it if it does.

## Sources

- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) (1.5, 5.6) and the [guidelines PDF](https://developer.apple.com/support/downloads/terms/app-review-guidelines/App-Review-Guidelines-English-UK.pdf) (5.6.1)
- [Apple: Ratings, reviews, and responses](https://developer.apple.com/app-store/ratings-and-reviews/)
- [App Store Connect Help: Respond to reviews](https://developer.apple.com/help/app-store-connect/monitor-ratings-and-reviews/respond-to-reviews/)
- [Developer forums: guideline 1.5 rejections](https://developer.apple.com/forums/tags/app-review/?page=6&sortBy=oldest)
- [David Smith, Design Notes 30](https://www.david-smith.org/blog/2023/03/06/design-notes-30/) and [his podcast on support](https://podsearch.david-smith.org/episodes/5214)
- [Michael Tsai: A Few Words About Indie App Business](https://mjtsai.com/blog/2025/01/31/a-few-words-about-indie-app-business/)
- [Indie Hackers: Start with customer support that won't scale](https://www.indiehackers.com/post/start-with-customer-support-that-wont-scale-1636ce7b03)
- [Indie Hackers: How do people handle customer support at the beginning?](https://www.indiehackers.com/post/how-do-people-handle-customer-support-at-the-beginning-6030a23ca2)
