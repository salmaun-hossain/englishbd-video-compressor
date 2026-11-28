# Android media workflow

The normal Android launcher enters device mode. The existing debug-only review route continues to open the approved V4 sample screens.

Android’s Storage Access Framework provides read access to videos chosen through the system picker and write access to a destination the user chooses. Native Android reads duration, dimensions and byte counts in the background and supplies a bounded local thumbnail when supported. The original is read through its selected URI. No broad storage permission is required.

The Flutter UI hands each clip and settings to AndroidX Media3 Transformer. Exports use the device encoder to create MP4 files. The user may select H.264 or HEVC, trim a single clip, choose an output size preset, and keep or remove audio. Presets cap the video bitrate using the estimated input bitrate when the original size is known. Exact output size depends on the device encoder and source. Results compare actual byte counts and indicate when an output is larger. Batch processing is sequential.

Completed files are stored in app-private storage with a local history entry. Saving copies an export through Android’s document picker. Sharing and external playback use URI grants. The history stores output references and basic source metadata, leaving source URI access to the live picker session. Android app backup is disabled. Removing a history entry deletes the app’s private copy.

The encoder currently runs with the app process. Foreground service recovery, durable batch state, device codec coverage, precise target-size retry, and independent QA remain pending.

[Android Media3 Transformer documentation](https://developer.android.com/media/media3/transformer/getting-started)
