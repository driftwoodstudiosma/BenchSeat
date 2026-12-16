# Out Loud Invoicing: monetization plan

_Version 0.3 · December 16, 2026 · includes the owner's decisions of December 13 and December 16 (team seats, sign-in, Android, Teams on hold). 2.0 stays free (PLAT-06) and pricing stays deferred (Requirements 27.1)._

## Summary

- **Decided:** Out Loud Invoicing launches free, and pricing may be added later.
- **Decided:** it stays one complete app. No Pro tier is planned. A Pro tier is noted as possible and is a deferred item.
- **Decided:** no promise is made to early users about what stays free.
- **Decided:** card payments and teams are deferred items, noted but not likely.
- **Short term (now to about six months after launch):** stay free, and do three small things so pricing can be added later without trouble.
- **Long term:** if pricing is added, it is most likely a price for the whole app. Three ways to do that are set out in section 5. None is chosen yet, and none needs to be until after launch.

Prices, commission rates and competitor plans below were checked on December 13, 2026 and change often. Revenue figures are arithmetic on stated assumptions, not forecasts. This is planning material, not financial or legal advice.

## 1. Where things stand

| Fact | What it means for pricing |
| --- | --- |
| 2.0 is free, with no purchases, subscriptions or ads, in the United States only (PLAT-06) | The first public version sets the expectation that the app is free. |
| No accounts and no servers | Any purchase must be handled on the device by Apple's StoreKit. There is nothing to bill "per user" or "per team", and no payment processing to take a cut of. |
| No analytics, tracking or third-party SDKs | No purchase SDKs (RevenueCat and similar are out). The only numbers available are Apple's own, plus reviews, support mail and testers. |
| The document is the product | Recommended rule for any future pricing: a person can always open, share and export the estimates and invoices they have already made. |
| Running cost is the Apple Developer Program fee and the owner's time | The app can stay free for a long time without losing money on each user. |

## 2. What the others charge

Every large competitor is a subscription, and most limit how many invoices a month the cheaper plans can send.

| App | Entry plan | Middle plan | Unlimited plan |
| --- | --- | --- | --- |
| Invoice Simple | Essentials, $6.99 a month, 3 invoices a month | Plus, $14.99 a month, 10 invoices a month | Premium, $21.99 a month or $219.99 a year |
| Invoice2go | Starter, about $6 to $8 a month, 2 invoices a month | Professional, about $10 to $12 a month, 5 invoices a month | Premium, about $40 to $45 a month |
| Joist | Basics, $8 a month, 5 estimates or invoices a month | Pro, $14 a month, unlimited | Elite, $32 a month, adds reports and change orders |

Sources disagree by a dollar or two on several of these, and on whether Joist still has a free plan. Check each company's own pricing page before quoting them anywhere.

Two things stand out:

- **A sole tradesperson who sends more than a handful of invoices pays $14 to $45 a month elsewhere.** A price well under that, with no invoice limit, would be clearly cheaper.
- **Competitors also earn from card payments** (roughly 3% of each invoice paid online). Out Loud Invoicing does not, so any future price has to carry the whole business.

## 3. The options that were considered

| Option | How it works | Outcome |
| --- | --- | --- |
| **A. Free first, pricing later** | Launch free. Decide on pricing after launch, with real users and reviews in hand. | **Chosen, December 13, 2026.** |
| B. Free with a paid tier from day one | Launch with a paid tier already in place. | Not chosen. More to build before launch, and the paid line would be drawn before anyone knows what users value. |
| C. One-time purchase from day one | Pay once to download or unlock. | Not chosen for launch. Remains one of the ways to price the whole app later (section 5). |
| D. Free trial, then subscription required, from day one | Full app for a set time, then pay to continue. | Not chosen for launch. Remains one of the ways to price the whole app later (section 5). |

## 4. Short term: launch free, and prepare (now to about six months after launch)

Stay free. Nothing for pricing is built in 2.0. Three things are worth doing now:

1. **Say "free", and never "free forever".** The App Store listing, the website and the app say what is true today: free, no purchases. Avoid "always free", "100% free" and any line about what will stay free. No promise is made to early users.
2. **Keep build numbers strictly increasing.** Apple's StoreKit records the app version and date of each person's first download. This costs nothing, promises nothing, and keeps open the choice to treat earlier users differently one day.
3. **Do the paperwork before any paid sale.** In App Store Connect, accept the Paid Apps agreement and enter tax and banking details, then enrol in the App Store Small Business Program. Under that program Apple's commission is 15% while yearly proceeds stay under $1 million, and developers new to the App Store qualify. The lower rate starts about two weeks after the end of the month in which enrolment is approved. This can wait until pricing is actually planned.

### What to learn while free

There is no analytics in the app, so use what exists:

- **App Store Connect:** downloads, active devices, retention and ratings (from people who share data with developers).
- **TestFlight and the release-candidate round:** ask every tester two questions. "What would you expect to pay for this?" and "Would you rather pay once or pay each year?"
- **Reviews and the support inbox:** note every mention of price and every comparison with another app.

### When to look at pricing again

Suggested conditions, not before six months after launch:

- Describe the job has met its quality bars in public use, not only in testing.
- The App Store rating is 4.5 or better with at least 50 ratings.
- At least 1,000 active devices a month.

## 5. Long term: if pricing is added

The app stays one complete app. If a price is added, it is a price for the whole app. Three ways to do that:

| Way | How it works | For | Against |
| --- | --- | --- | --- |
| 1. Paid download | The app costs a set price on the App Store. | Simplest: no purchase code in the app. People who downloaded it while it was free keep it, because that is how the App Store works. | No free trial is possible. Fewer people try a paid app. Income depends on new downloads. |
| 2. Free download, yearly subscription | Free for a trial period, then a yearly (or monthly) price to keep making documents. | Steady income that can pay for ongoing work on voice. A trial lets people see the app first. | Applies to everyone, including early users, unless decided otherwise at the time. People who stop paying must still reach their old documents. Tradespeople often dislike subscriptions. |
| 3. Free download, one-time unlock | Free for a trial period, then one payment to keep making documents. | Simple to explain; no subscription. A trial is possible. | Income stops when downloads slow. Applies to early users too, unless decided otherwise. |

No choice is needed now. The tester answers in section 4 are meant to settle it.

### Team seats, if way 2 is chosen

Apple's Group Purchases (multiseat subscriptions, iOS 27.3 and later for the full API; announced for the App Store this winter) let one person buy several seats of a subscription and invite others, who are never billed. With Apple-hosted invitations the App Store runs the invitations and each member gets their own purchase record, so no server and no sign-in are needed. Pricing can be per seat or up to five volume tiers, for example one plan that costs a boss about $12 a month for five seats. Limits: subscriptions only (not a paid download or one-time unlock), members need an Apple Account in the same storefront and an Apple device, and a seat only unlocks the app: each person keeps their own documents. Seats on Android would be a separate purchase in Google Play. A shared team workspace is a separate decision and is on hold (section 6).

### Price, for illustration

| Form | Example price | After Apple's 15% |
| --- | --- | --- |
| Yearly subscription | $49.99 a year | about $42.49 |
| Monthly subscription | $5.99 a month | about $5.09 |
| One-time price | $29.99 | about $25.49 |

These are starting points for discussion, set well below the competitors' unlimited plans. They are not tested prices.

### What that could earn

Simple arithmetic at the yearly price after commission. The numbers of customers are illustrations, not predictions.

| Paying customers | Yearly subscription, income a year | One-time price, income once |
| --- | --- | --- |
| 100 | about $4,250 | about $2,550 |
| 500 | about $21,250 | about $12,750 |
| 2,000 | about $85,000 | about $51,000 |

Only a small share of a free app's users usually pay, often a few percent. At 3%, 500 paying customers needs roughly 17,000 active users.

## 6. Deferred items

Noted so they are not lost. None is planned.

| Item | Status | Note |
| --- | --- | --- |
| A Pro tier (a free app with a paid level above it) | Deferred; possible, not guaranteed | Would only make sense once there are features beyond the complete app to put in it. |
| Taking card payments | Deferred; not likely | The biggest earner in this market, but needs a payment provider, accounts, servers and compliance work. |
| Teams and multiple users | On hold (December 16) | Crew seats need no server (section 5). A shared list can be iPhone-only through iCloud sharing with no server, or iPhone and Android on a server with sign-in. Routes and the recommended order: Requirements 27.1 and the Teams options page (https://claude.ai/artifact/CbJaNxXADhjMhNJC2VhtAt). |

Advertising and selling data are not on this list. PLAT-06 rules out advertising in 2.0, and both conflict with the app's privacy position.

## 7. Risks

| Risk | What reduces it |
| --- | --- |
| Early users are unhappy when a price arrives | Never say "free forever" (section 4). Give notice in the app and on the App Store before the change. Keep old documents reachable. |
| Too few people pay | Decide the form and the price with tester answers and real ratings in hand. |
| No analytics to tune pricing | Accept slower learning; Apple's sales and subscription reports need no code in the app. |
| A competitor copies voice entry | Keep the price low and keep improving the readers. |
| Apple rejects a purchase flow | Follow Apple's purchase guidelines exactly; plain wording; a visible Restore purchases button. |

## 8. Decisions

### Made by the owner on December 13, 2026

1. Option A is the plan: launch free, pricing possibly later.
2. No promise is made to early users about what stays free.
3. The app stays one complete app. A Pro tier is not planned; it is a deferred item.
4. Card payments and teams are deferred items, not likely.

### Made by the owner on December 16, 2026

1. No sign-in in 2.0. A later feature that needs a server may add optional Sign in with Apple for that feature only (Requirements 27.1).
2. If Android is built, it is a separate app with its own Play Store pricing; purchases do not carry across stores.
3. Teams is on hold. If pricing is a subscription, crew seats through Group Purchases are the first, server-free step (section 5).

### Still open, none needed before launch

1. Whether to add pricing at all, and when.
2. If so, which way (section 5) and at what price.
3. Whether earlier users are treated differently at that point.

## 9. What changes in the project if pricing is added

- **Requirements:** PLAT-06 and section 27.1 are revised; a new section with its own IDs covers the price, any trial, Restore purchases and what stays reachable without paying.
- **Technical design:** for ways 2 and 3, StoreKit 2 on the device, one place in OutLoudServices that answers what the person may do, and a StoreKit test configuration. Way 1 needs no code.
- **Styling Guidelines:** any purchase screen follows the voice table: plain words, no marketing words, no exclamation points, one filled button.
- **App Store:** the price or purchases appear on the listing; the privacy answers add purchase history if Apple's forms require it.

## Sources

- Invoice Simple pricing: https://www.invoicesimple.com/pricing and https://pricingsaas.com/companies/invoicesimple/diffs/2026Q2
- Invoice2go pricing: https://www.capterra.com/p/81858/Invoice2go/pricing/ and https://www.merchantmaverick.com/reviews/invoice2go-review
- Joist pricing: https://www.softwareadvice.com/accounting/joist-profile/
- App Store Small Business Program: https://developer.apple.com/app-store/small-business-program/
- Group Purchases (multiseat subscriptions): https://developer.apple.com/documentation/storekit/supporting-multiseat-purchases-in-your-app
- Recognising earlier customers with StoreKit: https://developer.apple.com/documentation/storekit/supporting-business-model-changes-by-using-the-app-transaction and https://developer.apple.com/videos/play/wwdc2025/241/
