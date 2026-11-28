# Video Compressor design review

All concepts use the shared EnglishBD Theme A palette, with a warm cream canvas and kingfisher-teal controls in light mode and deep green neutrals in dark mode. The Android prototype uses sample videos, results and pricing. The three concepts use the same review flow so that the differences in layout, visual hierarchy and density are easier to compare.

| Concept | Layout | Trade-off |
| --- | --- | --- |
| A · Minimal professional utility | Warm cream surface, one primary Home action and a separate Advanced screen. A matching dark mode is included. | The simplest starting point for compressing one clip. Batch and detailed output controls remain within reach. |
| B · Premium multimedia dashboard | Dark workspace, a larger visual focus on media, and side-by-side Home shortcuts. | Puts the queue and history higher on the screen. The secondary actions compete for attention on smaller phones. |
| C · Compact productivity | Tighter spacing and a list-first Home that moves quickly into file selection. | Leaves more room for lists and is useful for repeat jobs. It offers less immediate visual context for first-time users. |

**Recommendation · Concept A.** Selecting a clip is the most prominent action. Presets come before technical controls, and the sample result presents the original and compressed sizes before Save or Share.

## Concept A · blue, teal and gold

Version 3 carries the EnglishBD learner app’s blue and gold into Video Compressor. The blue media card anchors Home. Blue identifies the selected preset and encoding progress. Gold highlights the sample file-size savings. Teal still identifies the main commands. Light and dark modes each use the corresponding learner accents.

- [15 Android screens with the expanded palette](review/v3/overview.png)
- [Android motion recording with the expanded palette](review/v3/motion-preview.mp4)

## Concept A · revised media and motion

The revised Home leads with a sample clip and a primary action. The compression screen displays output estimates alongside three presets, with its main action pinned at the bottom. Processing animates a sample progress ring. Results animate the original and compressed size bars. Screen changes use short fades and small vertical transitions. These transitions respect Android’s reduced-motion setting.

- [Revised 15-screen Android overview](review/v2/overview.png)
- [Android motion recording](review/v2/motion-preview.mp4)

The sample coastal thumbnail was generated with the built-in ImageGen tool and saved to [assets/preview/coast.jpg](../assets/preview/coast.jpg). Prompt:

> Photorealistic-natural original landscape video sample thumbnail. Wide 16:9 aerial cinematic footage still of rugged basalt headlands on a quiet Atlantic coastline, deep teal sea with delicate white surf, wind-brushed green grass, late-afternoon overcast sky, real camera texture. A strong diagonal coast line with distinctive rock formations visible even in a small thumbnail. Natural color and exposure, no people, no text, no logos, no UI, no frame. This will be cropped edge to edge in an Android video compression preview.

## Original concept comparison

- [Three concepts at a glance](concepts/overview.png)
- [Concept A screens](concepts/concept-a/)
- [Concept B screens](concepts/concept-b/)
- [Concept C screens](concepts/concept-c/)
- [Original Concept A · 15-screen overview](review/overview.png)
- [Original Android screenshots](review/v1/)

The prototype supports interactive navigation, preset selection, trim endpoints and appearance changes. Files, encoding, history and purchases are represented by sample states for design review. The export buttons show a preview message.

## Approval

Approve Concept A or name the concept and screens to revise. Full media processing and release integrations follow explicit founder approval.
