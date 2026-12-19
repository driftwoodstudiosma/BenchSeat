## 19. Visual design

#### VIS-01 · Palette

**Priority:** Must

The app uses the Coastal Deep palette defined in the Styling Guidelines: navy ink #0B2033, blue accent #1B5D8C, accent tint #E0EAF3 and background #EEF2F6, with dark-mode values. Status colors are custom and apply to the status word only: Paid and Accepted green (#1E6B47), Unpaid and Expired ochre (#7A5410), Overdue rust (#93391C); Draft, Open, Declined, Void and Replaced use secondary text. No gradients. Documents (the PDF, the preview and the editor page) do not use the palette: they are black on white with the Stone total band (PDF-09).

**Acceptance**

- [ ] Colors are defined once in the asset catalog with light and dark variants; no color literals appear in views.

#### VIS-02 · Type and icons

**Priority:** Must

The interface uses SF Pro (the system font) and SF Symbols.

**Acceptance**

- [ ] No custom fonts or icon images are bundled for the interface. The only bundled font is the document face (PDF-01), which the interface never uses outside the document page.

#### VIS-03 · App icon

**Priority:** Must

The app has an Out Loud Invoicing app icon and logo mark, to be designed separately, with light, dark, clear and tinted variants.

**Acceptance**

- [ ] Design is pending; the requirement is a release blocker.

#### VIS-04 · System bars

**Priority:** Must

Navigation bars, bottom toolbars, keyboard bars and a sheet's pinned actions are iOS's own, with its glass; where the app pins a bar itself (the editor's and Preview's main buttons), it uses the system's glass buttons. The app adds no background, divider or shadow to a bar. One action per bar is tinted. Content (rows, cards, the page) has no glass, blur or material effect. There is no exception for the Documents search field: it is iOS's own, and so that it does not sit white on the pale page, the list's bottom scroll edge is hard, which puts Search and New on a plain band. An app-drawn search capsule with a hairline edge was tried first and turned down (December 18; https://claude.ai/artifact/YKgXKA5fHSFRTSftaHa2JL): opening system search from it moved the field to the top of the screen instead of above the keyboard, and the toolbar would only show it at a fixed width.

**Acceptance**

- [ ] No bar in the app has a custom background or a divider above it.
- [ ] With Reduce Transparency on, every bar button is readable.

---

