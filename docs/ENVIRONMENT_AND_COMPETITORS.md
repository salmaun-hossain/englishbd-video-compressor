# APP-003 discovery

28 November 2026 · Bangladesh time

## Reference access

The original Photo Compressor project is on another computer. The founder authorized using Work Hours Tracker as the reference and a distinct visual identity for APP-003. See [reference architecture](REFERENCE_REUSE.md).

## Development environment

| Check | Observed |
| --- | --- |
| Host | Apple Silicon, macOS 14.5, 8 GiB RAM |
| Free space | 34 GiB at discovery |
| Flutter and Dart | Flutter 3.50.1, Dart 3.14.0 |
| JDK | Zulu 21.0.6 |
| Android | Existing Android SDK and connected Android emulator |
| Gradle | The existing utility project uses Gradle 9.5.0. APP-003 compatibility is pending. |

## Competitor listing review

This review uses developer-authored Google Play descriptions. Navigation, ad timing, typography, actual paywalls, spacing, accessibility and processing behavior still need hands-on verification where available.

| App | Listing evidence | APP-003 design implication |
| --- | --- | --- |
| [Panda Video Compress & Convert](https://play.google.com/store/apps/details?id=com.pandavideocompressor) | Use-case presets, trim, offline processing, a free batch limit and a premium upgrade. | Give one-video compression the clearest entry point and disclose a batch limit before selection. |
| [Video Converter & Compressor](https://play.google.com/store/apps/details?id=com.inverseai.video_converter_compressor) | Resolution, frame rate, bitrate, audio tracks, codecs and batch processing. | Keep a visible output estimate and move uncommon controls into Advanced. |
| [VidCompact](https://play.google.com/store/apps/details?id=com.xvideostudio.videocompress) | Compression, conversion, trimming and editing tools. | Keep tools tied to the selected video and preserve a direct path from selection to export. |
| [YouCut](https://play.google.com/store/apps/details?id=com.camerasideas.trimmer) | Timeline editing and HD export controls in a broader video editor. | Pair trim endpoints with readable time values and a preview. |
| [Video Compressor by Nicolite](https://play.google.com/store/apps/details?id=cn.nicolite.videocompressor) | Target-size presets, system picker, on-device processing and a multi-video queue. | Explain which clips the app can access and distinguish target size from measured output. |
