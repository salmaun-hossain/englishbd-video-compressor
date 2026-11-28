# Video Compressor design review

The Android prototype uses sample videos, results and pricing. The three concepts use the same review flow so that the differences in layout, visual hierarchy and density are easier to compare.

| Concept | Layout | Trade-off |
| --- | --- | --- |
| A · Minimal professional utility | Light ivory surface, indigo controls, one primary Home action and a separate Advanced screen. A matching dark mode is included. | The simplest starting point for compressing one clip. Batch and detailed output controls remain within reach. |
| B · Premium multimedia dashboard | Dark workspace, lime highlights, a larger visual focus on media, and side-by-side Home shortcuts. | Puts the queue and history higher on the screen. The secondary actions compete for attention on smaller phones. |
| C · Compact productivity | Terracotta accents, tighter spacing and a list-first Home that moves quickly into file selection. | Leaves more room for lists and is useful for repeat jobs. It offers less immediate visual context for first-time users. |

**Recommendation · Concept A.** Selecting a clip is the most prominent action. Presets come before technical controls, and the sample result presents the original and compressed sizes before Save or Share.

## Android previews

- [Three concepts at a glance](concepts/overview.png)
- [Concept A screens](concepts/concept-a/)
- [Concept B screens](concepts/concept-b/)
- [Concept C screens](concepts/concept-c/)
- [Recommended concept · 15-screen overview](review/overview.png)
- [Original Android screenshots](review/v1/)

The prototype supports interactive navigation, preset selection, trim endpoints and appearance changes. Files, encoding, history and purchases are represented by sample states for design review. The export buttons show a preview message.

## Approval

Approve Concept A or name the concept and screens to revise. Full media processing and release integrations follow explicit founder approval.
