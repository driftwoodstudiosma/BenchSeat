# Rebuilding the Word copies

The Markdown files are the source of truth. These scripts make the review copies (.docx) from them.

Needs pandoc, python-docx and lxml. Run from this folder:

```
python3 build.py "../../Requirements/Out Loud Invoicing Requirements v2.md" "../../Requirements/Out Loud Invoicing Requirements v2.docx" "Out Loud Invoicing 2.0 · Product Requirements"
python3 fix.py "../../Requirements/Out Loud Invoicing Requirements v2.docx"
```

Do the same for the Styling Guidelines ("Out Loud Invoicing · Styling Guidelines") and the Technical Design ("Out Loud Invoicing 2.0 · Technical Design").

- `ref.docx` holds the styles (Arial, navy and blue headings, Letter, 1 in margins). `mkref.py` rebuilds it from pandoc's default.
- `build.py` converts with pandoc, puts Contents and section 1 on new pages, styles tables, sizes the screen 14 image and adds the header and Page X of Y footer. It expects the screen 14 image at `img/g14.png`; copy `Golden Screens/iPhone/Light mode/14 Estimate editor.png` there first.
- `fix.py` puts the XML in schema order so the file passes strict validation.
