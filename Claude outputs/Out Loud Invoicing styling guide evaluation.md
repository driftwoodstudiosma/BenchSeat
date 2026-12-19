# Out Loud Invoicing styling guide evaluation

_First step of the UI modernization and compatibility effort_

- **Date:** December 18, 2026
- **Reviewed:** Styling Guidelines 0.60, `CLAUDE.md`, the app's design system code, golden screens 05, 14, 19 and 27
- **Compared against:** Apple's current Human Interface Guidelines and Liquid Glass adoption guide, the iOS 27 SDK rules, App Review reporting from 2026, and public reviews of competing invoicing apps
- **Visuals:** [UI modernization options canvas](https://claude.ai/artifact/TPKvK52v9dA3pDUNicGsdn)
- **Nothing was changed.** The guide, `CLAUDE.md` and the code are as they were. Proposed wording is in section 5.

## 1. Summary

The guide is mostly sound. Most of it already matches what Apple asks for: native components first, SF Symbols, Dynamic Type, 44 pt targets, one filled action, quiet color, plain words, Apple's capitalization. None of that needs to change.

The glass problem comes from one sentence, repeated in three places, that uses web vocabulary for an iOS app. "Glass panels" as an AI tell means frosted cards on web pages. On iOS 26 and 27, glass is how the system itself draws bars and bar buttons. The guide's own rule has an exemption for native materials, but the two shorter copies of the rule dropped it, and those are the copies an agent reads first.

| Where | What it says | Exemption for system glass |
| --- | --- | --- |
| Styling Guidelines section 11, first row | No gradients, glowing borders, glass panels or layered shadows on custom controls | Yes: "Native iOS materials follow system conventions" |
| Styling Guidelines section 2.8, AI-tells scan | Lists "gradients, glass, pills everywhere…" as patterns that fail review | No |
| `CLAUDE.md` UI rules | Repeats the section 11 sentence | No |

The effect is visible in the code. The Documents list uses the system bottom bar, so it gets glass. The editor, Preview and the finished-document screen draw their own bottom bars with an opaque background, a divider and flat capsule buttons. The same screen has a glass top bar and a flat bottom bar.

Three things to do first:

1. Reword the glass rule in all three places so it bans glass in content and requires the system's glass in bars (section 5 has the wording).
2. Move the three custom bottom bars to a system bar with the system's button styles (canvas rows 1 and 3).
3. Add one precedence line near the top of the guide: where a rule and current iOS disagree about a bar, sheet, menu or keyboard, iOS wins.

On approval: nothing in this guide puts App Review at risk, and nothing in it helps either. See section 3.

## Owner decisions, December 18

These replace the recommendations below where they differ.

- **F2: option B.** The editor and Preview bottom bars become the system bottom toolbar. Glove-sized (52 pt) buttons are not a requirement for these bars.
- **F5: no change.** The finished document keeps the large Share beside the main action and the small Share in the top bar.
- **F6: agreed, thumbnails untouched.** The paper shadow on document thumbnails, the editor page and the preview page stays exactly as specified. Only the wording changes, so the rule no longer reads as a ban on the system's own glass shadow.
- **Color on glass: labels stay action blue.** Text and symbols on untinted glass buttons (Describe the Job, Type Instead, Share) are action blue, as the Top bubble already is. The one main action keeps the blue fill with white text. Keyboard helpers stay Ink, as section 4.4.1 requires. Still open: whether top-bar icons are blue or the system's default.
- **All other findings: agreed.**

## 2. What the research found

### Apple's design guidance

- **Glass belongs to bars and controls, not content.** Apple describes Liquid Glass as a separate layer for controls and navigation that floats above the content, and says plainly "Don't use Liquid Glass in the content layer." This is the right replacement for the guide's blanket ban: it keeps cards, rows and the page flat, which is what the guide wanted. ([Materials](https://developer.apple.com/design/human-interface-guidelines/materials))
- **Custom bar backgrounds are what Apple asks apps to remove.** The adoption guide asks apps to cut custom backgrounds in toolbars and navigation, because they sit over the system's glass and scroll edge effect. The app's three custom bottom bars are this case. ([Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass))
- **There is a supported way to keep a custom bar.** `safeAreaBar` registers a custom bar for the scroll edge effect, and the `glass` and `glassProminent` button styles give custom buttons the system look without hand-built effects. (same page)
- **Use glass sparingly on custom controls.** Apple warns against putting glass on many custom controls. The guide's caution is right for anything that is not a bar. (same page)
- **Color: tint one thing.** Apple says to tint the background of the primary action and leave other bar items monochrome. The guide's "one filled button" and the keyboard bar's "one blue shape" rules already match this. ([Color](https://developer.apple.com/design/human-interface-guidelines/color))
- **Toolbars.** One primary action in the prominent style at the trailing side; standard components so corner radii stay concentric with the bar. ([Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars))
- **Test the accessibility settings.** Apple asks apps to check custom elements with Reduce Transparency, Increase Contrast and the user's chosen glass look. The guide's review checklist does not list these yet. (Adopting Liquid Glass)

### The SDK timeline

- The project builds with the iOS 27 SDK (`CLAUDE.md`) with a minimum of iOS 26.
- With the iOS 27 SDK the opt-out key (`UIDesignRequiresCompatibility`) is ignored, so every standard bar, sheet and control is drawn in glass whatever the app prefers. The project does not use the key. ([Xcode 27 requirement write-up](https://dev.to/extensionbooster/xcode-27-requirement-what-breaks-before-april-2027-1kh1), [iOS 27 testing notes](https://www.testmuai.com/blog/ios-27-release/))
- From April 2027, uploads to App Store Connect must be built with the iOS 27 SDK. This is an SDK rule, not a rule that apps must use glass. ([migration guide](https://ecorpit.com/ios-27-liquid-glass-xcode-27-migration-guide-2026/))
- iOS 27 changed the scroll edge effect. A developer write-up reports that bars made with `safeAreaBar` now get the hard style, and an Apple engineer on the forums advises leaving the style on automatic instead of pinning it to soft. So the guide should not specify the fade. ([classmethod write-up](https://dev.classmethod.jp/en/articles/xcode-27-safeareabar-soft-to-hard/), [Apple forum thread](https://developer.apple.com/forums/thread/834059))

### Legibility, which matters for this audience

Liquid Glass drew real criticism for legibility, including in bright sunlight, and Apple added a Tinted option in iOS 26.1 that raises opacity and contrast. ([9to5Mac](https://9to5mac.com/2025/10/21/ios-26-1s-new-liquid-glass-setting-is-a-win-for-apple-and-users-alike/), [Gulf News](https://gulfnews.com/technology/companies/apple-yields-tinted-control-in-ios-261-beta-4-tones-down-liquid-glass-after-backlash-1.500315176)) For a user on a job site this supports the guide's instinct to be careful: system glass in bars only, the regular variant only, one tinted action, and the 7:1 contrast target kept for text in the content.

### AI tells

Write-ups on generated design agree on the tells: purple-to-blue gradients, glassmorphism cards, emoji icons, colored left borders, all-caps pill labels, generic copy and placeholder data. ([Towards AI](https://pub.towardsai.net/10-signs-of-ai-generated-design-and-how-to-make-yours-not-look-like-it-482ff7da81fc), [The Fountain Institute](https://www.thefountaininstitute.com/blog/signs-vibe-coded-ui), [Robots on Payroll](https://robotsonpayroll.substack.com/p/how-to-avoid-that-vibe-coded-look)) These are almost all about web pages. The guide's rules on gradients, emoji, left borders, eyebrow labels, hype words and placeholder names line up with this list and are worth keeping. The one item that does not transfer is glass: on the web it is a decoration someone added; on iOS it is the platform's own bars.

### Competing apps

- The category is Joist, Invoice2go, Invoice Simple and Jobber, with Joist the closest match for a solo operator who wants estimates and invoices on a phone. ([Jobber's roundup](https://www.getjobber.com/academy/best-invoice-app/), [Joist alternatives guide](https://www.lilachbullock.com/joist-alternatives/))
- Reviewers praise these apps for being simple and easy to use on site. Complaints are about price rises, glitches and support. I found no complaints about how they look. ([Joist reviews](https://www.capterra.com/p/230138/Joist/reviews/), [Invoice Simple on Trustpilot](https://uk.trustpilot.com/review/invoicesimple.com?page=4), [Invoice2go on Capterra](https://www.capterra.com/p/81858/Invoice2go/))
- Joist's App Store listing requires iOS 16, so it is built to run on older systems. An iOS 26-and-later app can look more current than an incumbent that has to support five iOS versions. This is my inference from the listing, not something a source states. ([Joist on the App Store](https://apps.apple.com/app/id592163563))

What this means: the guide's real differentiators are the document-first list, the page editor, no upsell and no CRM. A flat bottom bar is not one of them. Looking native to the current iOS is a cheap advantage here.

**Limit of this research:** I read listings and reviews. I did not install or screenshot the competing apps, so I can't describe their current screens.

## 3. Approval

- Apple has no rule against apps built with AI, and reviewers do not ask how an app was made. Apps built this way are rejected under the same sections as any other: 2.1 (unfinished screens, dead buttons), 4.2 (too thin, or a website in a wrapper), 4.3 (near copies of common apps) and 5.1.1 (privacy). ([Applora guide](https://www.applora.io/guides/app-store-review-2026), [Foresight Mobile](https://foresightmobile.com/blog/apple-rejecting-vibe-coded-apps), [Borel](https://borel.one/blog/does-apple-accept-ai-generated-apps))
- I found no guideline, and no reported case, of an app rejected for using or not using Liquid Glass. So the flat bars are a quality and consistency problem, not an approval problem.
- What does help with 4.2 is an app that is plainly native and does real work on the device: offline documents, PDF creation, the share sheet, voice entry, iCloud. The app already has these.
- The approval work that remains is outside this guide: the privacy policy and support URL, permission purpose strings for the microphone and speech, the App Privacy answers, and a build with no placeholder screens. The guide's rule against settings switches that hide unfinished features is useful for 2.1 and should stay Hard.

## 4. Findings and recommendations

Priority: **High** fixes the reported problem or a visible inconsistency. **Medium** is worth doing in this effort. **Low** is tidy-up.

### High

**F1. The glass rule is worded for the web and has lost its exemption.**
Finding: see the table in section 1. The section 2.8 checklist and `CLAUDE.md` both ban "glass" with no exemption, and `CLAUDE.md` marks section 11 as mandatory.
Recommendation: replace the sentence in all three places with the wording in section 5. Split it into two rules: no glass, blur or material effects in the content; bars and bar buttons use the system's glass.

**F2. Three bottom bars are custom, opaque and flat.**
Finding: `EditorView.bottomBar` (Describe the Job, Preview), `PreviewView.finalizeBar` (Finalize) and the action pair in `IssuedDocumentView` are drawn by the app with `Palette.background`, a `Divider` and the custom `PrimaryButtonStyle` and `OutlinedButtonStyle`. The top bar on the same screens is system glass. This is the pattern Apple asks apps to remove.
Recommendation: move each to `safeAreaBar` with `.buttonStyle(.glassProminent)` tinted with the accent for the main action and `.buttonStyle(.glass)` for the second. Keep the 52 pt height. Canvas row 1 shows today, option A (this recommendation) and option B (the system bottom toolbar, which gives smaller buttons). I recommend A because it keeps the glove-sized targets the guide asks for.

**F3. The golden screens draw bars flat, and agents are told to copy them.**
Finding: golden screen 05 draws Search and New as flat shapes on an opaque strip, although the app uses the system bar there. `CLAUDE.md` tells agents to copy the golden screens for spacing, type and color. The existing "iOS wins" rule covers only iPad and iPhone Duo.
Recommendation: extend "iOS wins" to every bar, sheet, menu and keyboard on every device, and state that golden screens fix content and wording for those, not their look. Redraw the bars when the golden screens are next redrawn (canvas row 2).

**F4. No precedence rule.**
Finding: the guide says to raise a conflict between a rule and a golden screen, but says nothing about a conflict between a rule and the system. The agent resolved the glass conflict in favor of the guide.
Recommendation: add one line to section 1: the system's current behavior, then the requirements, then this guide, then the golden screens.

### Medium

**F5. Share appears twice on a finished document.**
Finding: the top bar has a Share button and the action pair has a second one (golden screen 27, `IssuedDocumentView`).
Recommendation: one Share. Canvas row 3 moves the pair into a glass bottom bar and drops Share from the top bar, which also shows about 70 pt more of the page.

**F6. "Shadows only on things that represent paper" collides with system glass.**
Finding: system glass has its own shadow and highlight. Read literally, this rule and the Top bubble's "no custom shadow" forbid them.
Recommendation: scope the rule to content the app draws. Keep "no custom shadow" for anything the app adds on top of a system control.

**F7. The keyboard bar draws its own helpers.**
Finding: section 4.4.1 specifies custom capsules with a hairline, and its rule 2 bans shadow on helpers. The color rules (neutral helpers, one filled action) match Apple's guidance.
Recommendation: keep the color and order rules. Drop "no shadow" for anything the system draws. Consider placing the helpers with the keyboard toolbar placement so iOS groups and draws them (canvas row 5). This is the lowest-value change in this group, because the result looks close to today.

**F8. The keyboard colors in section 4 describe the old keyboard.**
Finding: the guide gives hex values for the keyboard tray and keys and calls them approximations. They describe the look before iOS 26.
Recommendation: delete the values. Keep "the keyboard is the system's" and take pictures of it from a real device.

**F9. The review checklist misses the glass settings.**
Finding: section 2.8 tests grayscale, largest text and VoiceOver, but not Reduce Transparency, Increase Contrast or the Tinted glass option.
Recommendation: add them to the sunlight test. Scope the 7:1 target to text in the content, since the app cannot guarantee a ratio on system glass.

**F10. "No card inside a card" now has more exceptions than uses.**
Finding: the rule's approved exceptions and neighbors include editor lines, the address suggestion card, the Job Details box, the What you said card, the Line items so far tray, the Finalized card and the empty-state card.
Recommendation: reword as "don't nest containers by default; a container needs a reason" and keep it Default. This removes the need to record an owner decision each time.

**F11. Describe the Job sheet uses text buttons where the system has shapes.**
Finding: Type Instead is a text button with no shape and Cancel is text. With gloves, a shape is easier to hit.
Recommendation: `.glass` for Type Instead, `.glassProminent` for Done Talking, and the system's cancel button for the sheet (canvas row 4). Check on a real build how iOS 27 draws the cancel button; I drew it as a close button and have not verified that.

### Low

**F12. The guide is hard for an agent to use.**
Finding: the file is about 95,000 characters. The change history is one paragraph of about 12,000 characters (13% of the file) before the first rule. Sixty versions in ten days have left rules spread across sections 2.5, 4, 5.1 and 11.
Recommendation: move the change history to its own file. Keep section 11 as the single list of rules with strictness, and have other sections point to it.

**F13. "Button labels of three words or fewer" contradicts the guide's own labels.**
Finding: Start Invoice from Estimate, Replace with New Version and Duplicate as New Invoice are four words.
Recommendation: say "short enough to fit on one line at the default text size".

**F14. App icon variants.**
Finding: section 12 lists light, dark and tinted. Current iOS also has clear variants and builds icons from layers.
Recommendation: add clear variants and layered artwork to the designer's brief.

### Keep as they are

These are doing their job and match Apple or the research on generated design: native components first; never hide the navigation bar; never rebuild a system screen; SF Symbols and Dynamic Type only; 44 pt and 52 pt targets; one filled action per screen; quiet status text with a word, never color alone (canvas row 6); no gradients, emoji icons, left-border stripes, eyebrow labels, sparkles or orbs in content; the voice table and word list; Apple's capitalization; the sample job; no settings switches for unfinished features; the Documents title menu; the total band.

## 5. Proposed wording

**Styling Guidelines section 11, replacing the first row with two rows:**

| Rule | Why it exists | Strictness |
| --- | --- | --- |
| No gradients, glowing borders, blur, glass or material effects on anything in the content: rows, cards, the page, sheets' contents and buttons inside them | The document and the money are the focal point. Effects on content are the clearest sign of a generated app. | Hard |
| Bars and the buttons in them use the system's own glass: navigation bars, bottom bars, keyboard bars and floating bar-style buttons. Use system bars, `safeAreaBar`, and the `glass` and `glassProminent` button styles. Never give a bar a custom background or divider, and never hand-build a glass effect. Tint only the one main action. | iOS draws its bars this way. A flat custom bar under a glass top bar looks unfinished, and custom bar backgrounds interfere with the system's scroll edge effect. | Hard |

**Styling Guidelines section 2.8, AI-tells scan:** "None of the patterns in section 11 appear in the content: gradients, glass or blur on cards and rows, pills everywhere, cards in cards, sparkles, eyebrow labels, hype words, decorative motion. System bars and their buttons are glass and are not part of this scan."

**Styling Guidelines section 1, new line:** "When this guide and the current iOS disagree about how a bar, sheet, menu, alert or the keyboard looks or behaves, iOS wins. Order of authority: iOS, then the requirements, then this guide, then the golden screens."

**`CLAUDE.md` UI rules, replacing the glass sentence:** "No gradients, glowing borders, blur, glass or material effects on content (rows, cards, the page, buttons inside content). Bars and bar buttons use the system's glass: system toolbars or `safeAreaBar`, with `.glassProminent` for the one main action and `.glass` for others; never a custom bar background or divider."

## 6. Suggested order of work

1. Apply the section 5 wording to the guide and `CLAUDE.md` (F1, F3, F4, F6).
2. Rebuild the three bottom bars and check them on a device in light, dark, Reduce Transparency, Increase Contrast and Tinted (F2, F5, F9).
3. Describe the Job sheet buttons (F11).
4. Guide tidy-up (F8, F10, F12, F13, F14), then the keyboard bar decision (F7).
5. Redraw the bars in the golden screens from a real build.

## 7. What I could not verify

- **Which screen the report was about.** You said Claude Code skipped glass buttons in "the toolbar". I inferred the editor's bottom bar from the code; the same pattern is in Preview and the finished-document screen.
- **How the result looks on a device.** The canvas approximates glass in a browser. Real glass varies with what is under it and with the user's settings.
- **The Documents New button.** It uses `.borderedProminent` in the system bar. I have not seen how iOS 27 draws it next to the search field; `.glassProminent` may be the better match.
- **Competing apps' current screens**, as noted in section 2.
- **App Review practice.** Apple publishes no rejection statistics. Section 3 rests on the guidelines and on third-party reporting.
