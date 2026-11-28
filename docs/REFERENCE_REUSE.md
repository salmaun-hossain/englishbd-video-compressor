# APP-003 reference architecture

The founder designated Work Hours Tracker as the reference after confirming Photo Compressor is on another computer. The reference is the `main` commit `4288c869a01d48fa695c1877fa7e4699e180d01c` in the [private Work Hours Tracker repository](https://github.com/salmaun-hossain/englishbd-work-hours-tracker).

| Reference component | Decision |
| --- | --- |
| Flutter Android shell, light/dark/system appearance, bottom navigation and feature boundaries | Reuse the structural patterns. The prototype uses one lightweight state holder for sample UI. Revisit the reference Riverpod/route separation when encoder and persistent state are added. |
| Android package separation and locally verified Flutter/JDK/SDK toolchain | Keep, with a fresh `com.englishbd.videocompressor` namespace. |
| Local preferences, diagnostics, consent, ad frequency and billing boundaries | Candidates for review after design approval. Work Hours Tracker tests and verification apply only to that app. |
| Shift tracking, jobs, wage calculations, work database and store art | Product-specific to the reference. |
| Video selection, preview, trim, compression, progress, queue and result states | New product-specific modules. The current prototype renders sample data for founder review. |

The prototype has its own visual identity, as requested by the founder. Its colors, layouts and screenshots derive from this project. The Work Hours Tracker reference commit is retained for technical review.
