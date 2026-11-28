import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import 'purchases.dart';

class VideoAds {
  static const _test = bool.fromEnvironment('VC_TEST_ADS');
  static const _production = bool.fromEnvironment('VC_PRODUCTION_ADS');
  static const _home = String.fromEnvironment('VC_HOME_BANNER');
  static const _history = String.fromEnvironment('VC_HISTORY_BANNER');
  static Future<bool>? _preparation;

  static String? bannerUnit({required bool history}) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    if (!kReleaseMode) {
      return _test ? 'ca-app-pub-3940256099942544/9214589741' : null;
    }
    final unit = history ? _history : _home;
    return _production &&
            RegExp(r'^ca-app-pub-7179434912496551/[0-9]{10}$').hasMatch(unit)
        ? unit
        : null;
  }

  static bool get enabled =>
      bannerUnit(history: false) != null || bannerUnit(history: true) != null;

  static Future<bool> prepare() async {
    if (!enabled) return false;
    final ready = await (_preparation ??= _initialize());
    return ready && await ConsentInformation.instance.canRequestAds();
  }

  static Future<bool> _initialize() async {
    final consent = Completer<void>();
    void done() {
      if (!consent.isCompleted) consent.complete();
    }

    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () => ConsentForm.loadAndShowConsentFormIfRequired((_) => done()),
        (_) => done(),
      );
      await consent.future.timeout(const Duration(minutes: 2));
      if (!await ConsentInformation.instance.canRequestAds()) return false;
      await MobileAds.instance.initialize();
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> privacyOptionsRequired() async =>
      enabled &&
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
}

class VideoBanner extends StatelessWidget {
  const VideoBanner({super.key, required this.history});
  final bool history;

  @override
  Widget build(BuildContext context) {
    final unit = VideoAds.bannerUnit(history: history);
    if (unit == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: purchases,
      builder: (context, _) {
        if (purchases.premium || purchases.initializing) {
          return const SizedBox.shrink();
        }
        return LayoutBuilder(
          builder: (context, bounds) {
            final width = bounds.maxWidth.floor();
            return width < 320
                ? const SizedBox.shrink()
                : _AdaptiveBanner(
                    key: ValueKey((unit, width)),
                    unit: unit,
                    width: width,
                  );
          },
        );
      },
    );
  }
}

class _AdaptiveBanner extends StatefulWidget {
  const _AdaptiveBanner({super.key, required this.unit, required this.width});

  final String unit;
  final int width;

  @override
  State<_AdaptiveBanner> createState() => _AdaptiveBannerState();
}

class _AdaptiveBannerState extends State<_AdaptiveBanner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      if (!await VideoAds.prepare() || !mounted) return;
      final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(
        widget.width,
      );
      if (!mounted || size == null) return;
      final ad = BannerAd(
        adUnitId: widget.unit,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (mounted && identical(ad, _ad)) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, _) {
            if (identical(ad, _ad)) {
              _ad = null;
              unawaited(ad.dispose());
            }
          },
        ),
      );
      _ad = ad;
      await ad.load();
    } catch (_) {
      final ad = _ad;
      _ad = null;
      await ad?.dispose();
    }
  }

  @override
  void dispose() {
    unawaited(_ad?.dispose());
    _ad = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Column(
        children: [
          Text('Advertisement', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 8),
          SizedBox(
            width: ad.size.width.toDouble(),
            height: ad.size.height.toDouble(),
            child: AdWidget(ad: ad),
          ),
        ],
      ),
    );
  }
}

class VideoAdPrivacy extends StatelessWidget {
  const VideoAdPrivacy({super.key});

  @override
  Widget build(BuildContext context) {
    if (!VideoAds.enabled) return const SizedBox.shrink();
    return FutureBuilder<bool>(
      future: VideoAds.privacyOptionsRequired(),
      builder: (context, status) {
        if (status.data != true) return const SizedBox.shrink();
        return ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Ad privacy options'),
          onTap: () => ConsentForm.showPrivacyOptionsForm((error) {
            if (error != null && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Ad privacy options are unavailable right now.',
                  ),
                ),
              );
            }
          }),
        );
      },
    );
  }
}
