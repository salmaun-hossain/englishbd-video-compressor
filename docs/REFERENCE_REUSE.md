# APP-003 reference architecture

The founder designated Work Hours Tracker as the reference after confirming Photo Compressor is on another computer. The reference is the `main` commit `4288c869a01d48fa695c1877fa7e4699e180d01c` in the [private Work Hours Tracker repository](https://github.com/salmaun-hossain/englishbd-work-hours-tracker).

| Reference component | Decision |
| --- | --- |
| Flutter Android shell, light/dark/system appearance, bottom navigation and feature boundaries | Reuse the structural patterns. The prototype uses one lightweight state holder for sample UI. Revisit the reference Riverpod/route separation when encoder and persistent state are added. |
| Android package separation and locally verified Flutter/JDK/SDK toolchain | Keep, with a fresh `com.englishbd.videocompressor` namespace. |
| Local preferences, diagnostics, consent, ad frequency and billing boundaries | Candidates for review after design approval. Work Hours Tracker tests and verification apply only to that app. |
| Shift tracking, jobs, wage calculations, work database and store art | Product-specific to the reference. |
| Video selection, preview, trim, compression, progress, queue and result states | New product-specific modules. The current prototype renders sample data for founder review. |

The prototype has a Video Compressor-specific layout. All three concepts use the shared EnglishBD Theme A colors, sourced from [the brand palette](https://github.com/salmaun-hossain/englishbd/blob/main/packages/design-tokens/src/tokens.css) (blob `8511b25667018271c21526b1767c9d38047b9a95`). The Flutter theme maps the source OKLCH values to 8-bit sRGB, with gamut clipping where needed. Secondary text is blended slightly toward the foreground for readability, and filled error controls use dark ink in dark mode.

Concept A v3 adds the learner app’s blue and gold accents from [the learner home palette](https://github.com/salmaun-hossain/englishbd/blob/main/apps/web/src/features/learning/components/learn-home.module.css) and [its dark theme](https://github.com/salmaun-hossain/englishbd/blob/main/apps/web/src/app/globals.css). Teal remains the action color. These accents give the media card, preset selection, progress and a completed result separate visual emphasis.
