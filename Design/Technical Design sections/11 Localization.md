## 11. Localization

- All strings, including PDF labels, live in Localizable.xcstrings with comments for translators. Plurals use the catalog's plural variations (for example "%lld unpaid invoices").
- PDF labels are looked up in the app's language when the document is finalized. The stored PDF is never redrawn, so a document stays in the language it was issued in (PDF-08).
- Formatting uses FormatStyle: Decimal.FormatStyle.Currency(code:locale:) for money, Date.FormatStyle for dates; parsing uses DecimalInput (section 4.4).
- Paper Size is set once at first launch from Locale.current.region: Letter for US, CA, MX, CO, CR, GT, SV, HN, NI, PA, DO and PH; A4 for every other region (PDF-02). There is no automatic value, and later region changes are ignored.
- Search folding is diacritic-insensitive, which matters for Spanish names (LIST-08).
- A pseudo-localization scheme in Xcode (double-length strings and accented characters) runs in UI tests to catch truncation (L10N-03).
- Spanish later (L10N-04): translations, Spanish number forms and markers for TextTidier, a Spanish TradeWords table, a Spanish training corpus and tagger model, and Spanish examples in the Apple model instructions. TextTidier is structured as per-language rule sets and the tagger is one model file per language, so Spanish is an addition, not a rewrite.

---

