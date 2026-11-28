# Video Compressor · APP-003

EnglishBD’s Android Video Compressor. The normal launcher accepts device videos through Android's system picker and uses the native Media3 encoder. The debug review routes retain the interactive V4 design prototype.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

On Android, select a video, choose a preset, and export to an Android destination. Use `flutter run --dart-define=VC_TEST_ADS=true` to exercise Google’s official test banners.

See the [design review](design/DESIGN_REVIEW.md), [reference architecture](docs/REFERENCE_REUSE.md), [media workflow](docs/MEDIA_ARCHITECTURE.md), [AdMob configuration](docs/ADMOB_CONFIGURATION.md), and [project status](PROJECT_STATUS.md).
