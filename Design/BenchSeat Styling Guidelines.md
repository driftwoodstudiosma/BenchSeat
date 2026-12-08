# BenchSeat Styling Guidelines

_How BenchSeat looks, feels and reads_

- **Document version:** 0.2 (placeholder)
- **Date:** December 8, 2026
- **Status:** Placeholder; sections marked TO DO will be filled in through design iterations. Section 9 (Never do) is in force now.
- **Source of truth:** This Markdown file. The .docx next to it is a review copy.

## Contents

- [1. About these guidelines](#1-about-these-guidelines)
- [2. Principles](#2-principles)
- [3. Voice and tone](#3-voice-and-tone)
- [4. Layout and components](#4-layout-and-components)
- [5. Color](#5-color)
- [6. Typography and icons](#6-typography-and-icons)
- [7. Status, motion and empty states](#7-status-motion-and-empty-states)
- [8. Documents (PDF templates)](#8-documents-pdf-templates)
- [9. Never do](#9-never-do)
- [10. Brand identity](#10-brand-identity)
- [11. References](#11-references)

---

## 1. About these guidelines

These guidelines describe how BenchSeat looks, feels and reads. The requirements say what the app does; the technical design says how it is built; this document says how it should come across to a tradesperson holding a phone in a truck.

They are written for two audiences: people designing and reviewing screens, and AI coding agents building them. Agents should treat section 9 (Never do) as hard rules and everything else as the default unless a person says otherwise.

> **Note:** Status: placeholder. Sections marked TO DO will be filled in through design iterations. Sections without that mark record decisions already made.

---

## 2. Principles

- Native first. Use the iOS 26 system components and let the platform supply the polish.
- The document is the product. The estimate or invoice the customer receives gets the most design care.
- One distinctive idea, used with restraint, rooted in the trades. Not ten small flourishes.
- Quiet by default. Color, weight and motion are spent only where they carry meaning.
- Plainspoken. The app talks like a tradesperson, not like a marketing page.

> **Note:** TO DO: Expand each principle with a short example of a good and a bad application.

---

## 3. Voice and tone

- Short, plain, direct. "New estimate", "Mark paid", "Owed", "Due Mar 16".
- No slogans, no exclamation points, no "Let's get started".
- No marketing words: effortless, seamless, made easy, supercharge, magic, smart.
- Do not explain what is obvious. Helper text only where a person would otherwise get stuck.
- Errors say what happened and what to do next, in one or two short sentences.

> **Note:** TO DO: Add a word list (preferred terms and terms to avoid), and before-and-after examples for buttons, empty states, confirmations and errors.

---

## 4. Layout and components

- Use native lists, navigation bars, toolbars, search, sheets and forms. Do not rebuild them.
- Primary actions live in the toolbar or as the system-styled prominent button, not as custom floating pills.
- Group with native list sections, not stacks of custom cards.

> **Note:** TO DO: Spacing scale, density targets, when a card is appropriate, row anatomy for the document list, editor page anatomy, sheet anatomy, iPad and iPhone Duo layouts.

---

## 5. Color

| Token | Light | Use |
| --- | --- | --- |
| ink | #0C2437 | Primary text |
| accent | #126F9C | Tint for interactive elements; the open line outline |
| tint | #DFF0F4 | New and voice-added line highlight |
| surface | #F3F7F8 | Background |
| paid | #15803D | Paid and Accepted |
| due | #92400E | Unpaid, Overdue, Expired |

- Palette: Chambray Coastal. No gradients.
- The accent marks what can be tapped. It is not decoration.
- Status color always comes with text; color alone never carries meaning.

> **Note:** TO DO: Dark mode values, where each color may and may not appear, contrast pairs.

---

## 6. Typography and icons

- SF Pro (system font) with Dynamic Type text styles only.
- SF Symbols only. No emoji as icons.

> **Note:** TO DO: Type hierarchy per screen, number formatting (tabular figures for money), symbol choices for each action and status.

---

## 7. Status, motion and empty states

> **Note:** TO DO: How statuses are shown (preferably quiet text with a small symbol rather than filled pills), the single list of allowed animations, empty-state wording and layout, sample data rules.

---

## 8. Documents (PDF templates)

> **Note:** TO DO: Design brief and specifications for the three templates: grid, type scale, header arrangements, logo placement, line table, totals, footer, how the brand idea appears on paper.

---

## 9. Never do

These patterns make an app look machine-made. They are hard rules for every screen, document and string.

- No gradients in the app interface, including gradient text and gradient buttons. Brand identity work by a designer (app icon, illustrations) is exempt.
- No cream or beige backgrounds combined with serif display headlines and terracotta or clay accents in the app interface. Serif type is allowed in PDF templates.
- No custom headers that replace the navigation bar; never hide the navigation bar.
- No hero banners, slogans or marketing taglines on everyday screens. First-run onboarding and App Store screenshots are exempt.
- Prefer native list rows. Use a card only when the content is a physical object, such as a document thumbnail. Never use stacks of cards as the default container.
- Shadows only on things that represent paper: document thumbnails, the editor page and the preview page. No shadows on rows, cards, buttons or containers; sheets and menus use the system's own.
- Colored stripes or bars only when the color encodes data (for example a category). Never as decoration, and never as a left-border accent on cards or callouts.
- No emoji used as icons; no sparkle icons for AI or voice features. Emoji typed by users in their own content are fine.
- No glass or blur effects beyond what the system components already provide.
- Motion only when it shows a change of state (a status changing, a line being added or removed, moving between screens) or live feedback (the microphone level while listening). No animation on appear, no idle pulsing or bouncing. Always respect Reduce Motion.
- No color literals in views; interface colors come from the asset catalog. PDF template colors are defined in the template definitions, not in views.
- No marketing words or exclamation points in interface copy.
- No placeholder names like John Doe or Acme in samples, previews or screenshots.
- No settings switches that hide unfinished features; unfinished work stays behind build flags in debug and TestFlight builds. Real user preferences (for example tax on or off) are fine.

> **Note:** TO DO: Review this list after the first native mockup pass and add anything new. Revised December 8, 2026: rules on gradients, serif, banners, cards, shadows, stripes, motion, color literals and settings clarified.

---

## 10. Brand identity

> **Note:** TO DO: Brief for a human designer: wordmark, logo mark and app icon (light, dark and tinted), the distinctive trade-rooted idea, and where it appears in the app and on documents.

---

## 11. References

- BenchSeat Requirements v2 (Requirements/), especially PLAT-05 and VIS-01 to VIS-03.
- BenchSeat Technical Design v2 (Design/), section 10 Design system implementation.
- Apple Human Interface Guidelines for iOS and iPadOS.
