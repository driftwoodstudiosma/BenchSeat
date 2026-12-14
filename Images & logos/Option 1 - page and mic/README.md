# App icon: option 1, "Page and mic"

One of the ten options on the app icon canvas (https://claude.ai/artifact/LTD1LCorsToTJBR3hoCpKk), kept as an alternative to option 10, which is the chosen placeholder. A white page with its folded corner, and the mic sitting on it in action blue. The most literal: say it, get a document.

**Status: alternative, not in use.** To switch to this icon, copy this folder's `AppIcon.appiconset` into `OutLoudInvoicingCodebase/OutLoud/Resources/Assets.xcassets/`, replacing the one there. The final icon is still designer work on the owner's list (review items F2 and E10).

## Files

| File | What it is | Used for |
| --- | --- | --- |
| `AppIcon.appiconset/` | Light, dark and tinted 1024 × 1024 PNGs with their `Contents.json` | The Xcode icon set, named AppIcon |
| `Out Loud Invoicing app icon.svg` | The light icon as a vector, 1024 × 1024 | The master. Make any other size or format from this. |
| `Out Loud Invoicing app icon dark.svg` | Dark appearance | Source of the dark PNG |
| `Out Loud Invoicing app icon tinted.svg` | Tinted appearance, grayscale | Source of the tinted PNG |
| `Icon Composer layers/` | The light icon split into its background and two layers | Importing into Apple's Icon Composer, if the app moves to a layered icon |
| `Out Loud Invoicing app icon preview.png` | The light and dark icons with the corner mask iOS applies | Looking at it; not used in the app |

## Rules for these files

- The PNGs are square, opaque and have no rounded corners. iOS applies the corner mask; never draw corners into the file.
- Background: action blue #1B5D8C (navy #0B2033 in dark). Colors come from the Styling Guidelines (Coastal Deep). Dark uses the navy background, as chosen for option 10, with a slightly dimmed page.
- The 1024 PNG is also the App Store icon. No text or wordmark is in the icon.
- Check the dark and tinted appearances in Xcode's icon preview and on a real phone before using this icon in a build. Follow Apple's current Human Interface Guidelines over this file.
