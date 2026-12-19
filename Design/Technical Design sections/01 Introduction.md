## 1. Introduction

### 1.1 Purpose

This document describes how Out Loud Invoicing 2.0 will be built. What the product is and why (the document is the product; Describe the job as the lead feature) is set out in Requirements section 2.1; this document only follows it. It turns the behavior specified in Out Loud Invoicing Requirements v2 into an architecture, a data model, algorithms, component designs, a test strategy and a delivery plan. A developer should be able to start the Xcode project from this document and know where every requirement lives in code.

### 1.2 Audience

The primary readers are the engineers building the app, including AI coding agents working from this document. The product owner should read sections 2, 3 and 18 to confirm that the plan matches the product.

### 1.3 Related documents

- Out Loud Invoicing Requirements v2 (Requirements/Out Loud Invoicing Requirements v2.md). Requirement IDs such as LIST-05 and VOICE-12 refer to it.
- v1 code review (Claude Doc titled “BenchSeat v1 code review”): what was wrong with v1 and what to keep.
- the design canvas: document list, editor with line sheet, voice flow, color directions.

### 1.4 Conventions

- Design decisions are numbered TD-nn and state the decision and the reason. Changing one requires updating this document.
- Code is illustrative Swift that uses APIs available from iOS 26; the app is built with the current SDK (iOS 27 or later, PLAT-02). It shows shape and intent. Exact API signatures must be checked against the SDK at implementation time, especially for frameworks that are new in iOS 26 (SpeechAnalyzer, Foundation Models).
- Names in code font are proposed type, file and module names.

### 1.5 Guiding constraints

Five constraints shape almost every decision below.

- No servers and no accounts. Everything runs on the device and in the user's private iCloud database (PRIV-01, SYNC-01).
- No third-party dependencies (PLAT-03). Every capability comes from Apple frameworks or from code in this repository.
- Finalized documents are immutable (LIFE-02). This removes most sync conflicts and makes the issued PDF the legal record.
- The CloudKit production schema can only grow (DATA-03). The model must be right before the first production deploy.
- v1 failed in specific, known ways: logic in views, string-typed data, saving on every keystroke, file I/O while drawing rows, unchecked model output. Each has a named countermeasure in this design.

---

