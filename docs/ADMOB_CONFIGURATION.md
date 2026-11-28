# APP-003 AdMob configuration

[Video Compressor in AdMob](https://admob.google.com/v2/apps/3430403029/overview) is a separate Android app record under the authorized EnglishBD publisher. Its Google Mobile Ads App ID is `ca-app-pub-7179434912496551~3430403029`. The app was registered as unlisted. The Play package to link is `com.englishbd.videocompressor`.

| Unit | Format | Integration status |
| --- | --- | --- |
| VC_HOME_BANNER | Banner | Consent-gated adaptive placement in the app |
| VC_HISTORY_BANNER | Banner | Consent-gated adaptive placement in the app |
| VC_RESULT_NATIVE | Native advanced | Provisioned |
| VC_TASK_INTERSTITIAL | Interstitial | Provisioned |
| VC_BATCH_REWARDED | Rewarded | Provisioned |
| VC_REWARDED_INTERSTITIAL | Rewarded interstitial | Provisioned and disabled in app |
| VC_APP_OPEN | App open | Provisioned and disabled in app |

Full unit IDs are recorded in [config/admob.json](../config/admob.json). The optional advanced-controls reward has no approved distinct placement yet.

Home and History reuse the reference application's consent and adaptive sizing patterns. A debug build with `--dart-define=VC_TEST_ADS=true` uses Google’s sample app and test banner IDs. The release manifest uses the APP-003 app ID. A release needs `VC_PRODUCTION_ADS=true` plus the mapped Home and History IDs before it makes banner requests.

The public [app-ads.txt](https://englishbd.com/app-ads.txt) returned the EnglishBD publisher record. App-level readiness remains pending while Video Compressor is unlisted. Store linkage, app verification, regional privacy messaging, premium ad suppression, and live monetization validation remain release gates.

Sources are the [Google Flutter banner guide](https://developers.google.com/admob/flutter/banner) and [Google UMP setup guide](https://developers.google.com/admob/flutter/privacy).

Version 2 is configured with APP-003 Home and History production banner IDs. Requests still depend on UMP consent and AdMob app readiness. The signed version 1 draft has advertising disabled and must be replaced by a verified newer bundle before release.
