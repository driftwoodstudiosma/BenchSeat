# Images & logos

## App icon: option 10, "Spoken on paper"

Chosen by the owner on December 13, 2026 from the ten options on the app icon canvas (https://claude.ai/artifact/LTD1LCorsToTJBR3hoCpKk). A waveform printed across a white page, above the Stone total band, on Coastal Deep navy.

**Status: placeholder.** Good enough for TestFlight builds. The final icon is still designer work on the owner's list (review items F2 and E10); when it arrives, it replaces these files under the same names.

## Files

| File | What it is | Used for |
| --- | --- | --- |
| `AppIcon.appiconset/` | Light, dark and tinted 1024 × 1024 PNGs with their `Contents.json` | Copy the whole folder into `OutLoudInvoicingCodebase/OutLoud/Resources/Assets.xcassets/` (milestone M0 or M12). The app's icon set is named AppIcon. |
| `Out Loud Invoicing app icon.svg` | The light icon as a vector, 1024 × 1024 | The master. Make any other size or format from this. |
| `Out Loud Invoicing app icon dark.svg` | Dark appearance | Source of the dark PNG |
| `Out Loud Invoicing app icon tinted.svg` | Tinted appearance, grayscale | Source of the tinted PNG |
| `Icon Composer layers/` | The light icon split into background, page, and waveform with total band | Importing into Apple's Icon Composer, if the app moves to a layered icon |
| `Out Loud Invoicing app icon preview.png` | The light and dark icons with the corner mask iOS applies | Looking at it; not used in the app |

## Rules for these files

- The PNGs are square, opaque and have no rounded corners. iOS applies the corner mask; never draw corners into the file.
- Colors come from the Styling Guidelines: navy #0B2033, action blue #1B5D8C, Stone #ECEAE6, separator gray #C9D2DA. Dark keeps the navy #0B2033 background, so the light and dark icons match and the square still shows on black wallpaper, with a slightly dimmed page. (Chosen December 13 over a near-black background.)
- The 1024 PNG is also the App Store icon. No text or wordmark is in the icon.
- Check the dark and tinted appearances in Xcode's icon preview and on a real phone before the first TestFlight build. Apple's requirements for these appearances, and for layered icons made in Icon Composer, change between iOS versions; follow the current Human Interface Guidelines over this file.
