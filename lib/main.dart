import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'englishbd_colors.dart';
import 'monetization/video_ads.dart';
import 'monetization/purchases.dart';

part 'studio_preview.dart';
part 'media_workflow.dart';

void main() {
  final route = ui.PlatformDispatcher.instance.defaultRouteName;
  final segments = Uri.tryParse(route)?.pathSegments ?? [];
  runApp(
    VideoCompressor(
      previewMode: segments.isNotEmpty,
      initialScreen: segments.length > 1 ? segments[1] : 'home',
      concept: segments.isEmpty ? 'a' : segments.first,
    ),
  );
}

class VideoCompressor extends StatefulWidget {
  const VideoCompressor({
    super.key,
    this.initialScreen = 'home',
    this.concept = 'a',
    this.previewMode = true,
  });
  final String initialScreen;
  final String concept;
  final bool previewMode;

  @override
  State<VideoCompressor> createState() => _VideoCompressorState();
}

class _VideoCompressorState extends State<VideoCompressor> {
  final rootMessenger = GlobalKey<ScaffoldMessengerState>();
  List<_DeviceClip> deviceClips = [];
  final currentDeviceExports = <_DeviceExport>[];
  final deviceHistory = <_DeviceExport>[];
  bool pickingDevice = false;
  bool deviceBusy = false;
  bool deviceCancelled = false;
  int? deviceProgress;
  int deviceJobIndex = 0;
  String? deviceMessage;
  RangeValues? deviceTrim;
  late String screen = widget.initialScreen;
  late ThemeMode mode = screen == 'dark' || widget.concept == 'b'
      ? ThemeMode.dark
      : ThemeMode.light;
  String preset = 'Balanced';
  bool keepAudio = true;
  final selected = <String>{'Coast walk.mp4'};
  final queuedClips = <String>{'Coast walk.mp4', 'City dusk.mp4'};
  String pickerQuery = '';
  int comparison = 0;
  _SampleClip get activeClip => _SampleClip.clips.firstWhere(
    (clip) => selected.contains(clip.name),
    orElse: () => _SampleClip.coast,
  );
  final outputOptions = <String, String>{};
  bool encodingBatch = false;
  int get presetIndex => switch (preset) {
    'Smaller file' => 1,
    'Higher quality' => 3,
    _ => 2,
  };
  Iterable<_SampleClip> get batchClips =>
      _SampleClip.clips.where((clip) => queuedClips.contains(clip.name));
  double get sampleOutput => activeClip.sizes[presetIndex];
  String formatMb(double value) => '${value.toStringAsFixed(1)} MB';
  double get sampleInput => activeClip.sizes.first;
  double batchSizeAt(int index) =>
      batchClips.fold(0.0, (size, clip) => size + clip.sizes[index]);

  void startEncoding({bool batch = false}) {
    encodingBatch = batch;
    open('processing');
  }

  void openHistoryResult(_SampleClip clip) {
    selected
      ..clear()
      ..add(clip.name);
    preset = 'Balanced';
    encodingBatch = false;
    open('result');
  }

  RangeValues trim = const RangeValues(8, 34);
  bool get studio => widget.concept == 'a';

  void open(String target) => setState(() {
    if (target == 'premium' && !widget.previewMode) unawaited(purchases.load());
    if (target == 'selection') pickerQuery = '';
    if (target == 'compare') comparison = 0;
    screen = target;
  });

  @override
  void initState() {
    super.initState();
    if (!widget.previewMode) {
      unawaited(loadDeviceHistory());
      unawaited(purchases.start());
    }
  }

  Future<void> loadDeviceHistory() async {
    try {
      final records = await _media.invokeListMethod<Map<Object?, Object?>>(
        'history',
      );
      if (!mounted || records == null) return;
      setState(() {
        deviceHistory
          ..clear()
          ..addAll(records.map(_DeviceExport.fromHistory));
      });
    } on PlatformException {
      // The rest of the application works even if local history cannot be read.
    }
  }

  Future<void> deleteDeviceExport(_DeviceExport export) async {
    try {
      final deleted = await _media.invokeMethod<bool>('delete', {
        'id': export.id,
      });
      if (!mounted || deleted != true) return;
      setState(() {
        deviceHistory.removeWhere((item) => item.id == export.id);
        currentDeviceExports.removeWhere((item) => item.id == export.id);
      });
    } on PlatformException catch (error) {
      if (mounted) {
        notifyDevice(error.message ?? 'The local export could not be removed.');
      }
    }
  }

  Future<void> playDeviceVideo(
    _DeviceExport export, {
    bool original = false,
  }) async {
    try {
      await _media.invokeMethod<void>(
        'play',
        original ? {'uri': export.clip.uri} : {'id': export.id},
      );
    } on PlatformException catch (error) {
      if (mounted) {
        notifyDevice(error.message ?? 'The video could not be opened.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    scaffoldMessengerKey: rootMessenger,
    debugShowCheckedModeBanner: false,
    themeMode: mode,
    theme: makeTheme(Brightness.light),
    darkTheme: makeTheme(Brightness.dark),
    home: Builder(builder: (context) => page(context)),
  );

  ThemeData makeTheme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final palette = dark ? EnglishBdColors.dark : EnglishBdColors.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: palette.primary,
          brightness: brightness,
        ).copyWith(
          primary: palette.primary,
          onPrimary: palette.onPrimary,
          primaryContainer: palette.accent,
          onPrimaryContainer: palette.onAccent,
          secondary: palette.onSecondary,
          onSecondary: palette.card,
          secondaryContainer: palette.secondary,
          onSecondaryContainer: palette.onSecondary,
          surface: palette.card,
          onSurface: palette.ink,
          onSurfaceVariant: Color.lerp(palette.onMuted, palette.ink, .22),
          surfaceContainer: palette.muted,
          surfaceContainerHigh: palette.secondary,
          outlineVariant: palette.border,
          error: palette.error,
          onError: dark ? palette.canvas : palette.onError,
        );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.canvas,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.card,
        indicatorColor: palette.accent,
      ),
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
    );
  }

  static const titles = {
    'home': 'Video Compressor',
    'dark': 'Video Compressor',
    'selection': 'Select videos',
    'compression': 'Compression',
    'advanced': 'Advanced settings',
    'trim': 'Trim video',
    'batch': 'Batch compression',
    'processing': 'Compressing video',
    'result': 'Video compressed',
    'compare': 'Before & after',
    'history': 'History',
    'premium': 'Video Compressor Pro',
    'settings': 'Settings',
    'error': 'Video unavailable',
    'empty': 'History',
  };

  Widget page(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final root = {
      'home',
      'dark',
      'history',
      'empty',
      'settings',
    }.contains(screen);
    final compact = widget.concept == 'c';
    final padding = compact ? 18.0 : 24.0;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: root || (!widget.previewMode && deviceBusy)
            ? null
            : IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => open(switch (screen) {
                  'advanced' || 'trim' || 'processing' => 'compression',
                  'compare' => 'result',
                  'compression' || 'batch' || 'error' => 'selection',
                  _ => 'home',
                }),
              ),
        title: const Row(
          children: [
            Icon(Icons.video_file_outlined, size: 23),
            SizedBox(width: 8),
            Text(
              'EnglishBD',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          if (root)
            IconButton(
              tooltip: 'Premium',
              onPressed: () => open('premium'),
              icon: const Icon(Icons.workspace_premium_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 610),
            child: AnimatedSwitcher(
              duration: _motionTime(context, 250),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, .025),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: ListView(
                key: ValueKey(screen),
                padding: EdgeInsets.fromLTRB(
                  padding,
                  compact ? 14 : 24,
                  padding,
                  padding,
                ),
                children: [
                  Text(
                    widget.previewMode
                        ? 'Design preview • Sample data'
                        : 'On-device video tools',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 11),
                  Text(
                    titles[screen] ?? 'Video Compressor',
                    style: TextStyle(
                      fontSize: compact ? 29 : 34,
                      height: 1.08,
                      letterSpacing: -1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: compact ? 15 : 23),
                  ...content(context),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: studio && screen == 'compression'
          ? Material(
              color: colors.surface,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(24, 0, 24, 5),
                child: action(
                  'Compress video',
                  widget.previewMode
                      ? () => startEncoding()
                      : deviceClips.isEmpty
                      ? null
                      : encodeDeviceVideos,
                ),
              ),
            )
          : root
          ? NavigationBar(
              selectedIndex: screen == 'settings'
                  ? 2
                  : screen == 'history' || screen == 'empty'
                  ? 1
                  : 0,
              onDestinationSelected: (index) =>
                  open(['home', 'history', 'settings'][index]),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.compress),
                  label: 'Compress',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history),
                  label: 'History',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  label: 'Settings',
                ),
              ],
            )
          : null,
    );
  }

  Future<void> pickDeviceVideos({bool append = false}) async {
    if (pickingDevice) return;
    setState(() => pickingDevice = true);
    try {
      final result = await _media.invokeListMethod<Map<Object?, Object?>>(
        'pick',
      );
      if (!mounted || result == null || result.isEmpty) return;
      setState(() {
        final clips = {
          if (append)
            for (final clip in deviceClips) clip.uri: clip,
          for (final data in result)
            (data['uri']! as String): _DeviceClip.fromMap(data),
        };
        deviceClips = clips.values.toList(growable: false);
        deviceTrim = null;
        deviceMessage = null;
        screen = deviceClips.length == 1 ? 'compression' : 'batch';
      });
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() {
          deviceMessage = error.message;
          screen = 'error';
        });
      }
    } finally {
      if (mounted) setState(() => pickingDevice = false);
    }
  }

  int get deviceHeight => int.parse(
    outputOptions['Resolution']?.replaceFirst('p', '') ??
        (preset == 'Smaller file'
            ? '480'
            : preset == 'Higher quality'
            ? '1080'
            : '720'),
  );

  int deviceBitrateFor(_DeviceClip clip) {
    final (limit, ratio) = switch (preset) {
      'Smaller file' => (850000, .44),
      'Higher quality' => (4000000, .82),
      _ => (1900000, .62),
    };
    if (clip.bytes <= 0) return limit;
    final audioAllowance = keepAudio && clip.hasAudio ? 128000 : 0;
    final sourceBitrate = 8000 * clip.bytes / clip.durationMs;
    return (sourceBitrate * ratio - audioAllowance).round().clamp(
      100000,
      limit,
    );
  }

  Future<void> encodeDeviceVideos() async {
    if (deviceBusy || deviceClips.isEmpty) return;
    final clips = List<_DeviceClip>.of(deviceClips);
    final trimRange = clips.length == 1 ? deviceTrim : null;
    setState(() {
      deviceBusy = true;
      deviceCancelled = false;
      deviceProgress = null;
      deviceJobIndex = 0;
      currentDeviceExports.clear();
      screen = 'processing';
    });
    final timer = Timer.periodic(const Duration(milliseconds: 250), (_) async {
      try {
        final percent = await _media.invokeMethod<int>('progress');
        if (mounted && deviceBusy) setState(() => deviceProgress = percent);
      } on PlatformException {
        // The encoder can end while a final progress request is in flight.
      }
    });
    try {
      for (final (index, clip) in clips.indexed) {
        if (deviceCancelled) break;
        if (mounted) {
          setState(() {
            deviceJobIndex = index;
            deviceProgress = null;
          });
        }
        final data = await _media.invokeMapMethod<String, Object>('encode', {
          'uri': clip.uri,
          'height': deviceHeight,
          'bitrate': deviceBitrateFor(clip),
          'sizePriority': preset == 'Smaller file',
          'name': clip.name,
          'inputBytes': clip.bytes,
          'durationMs': clip.durationMs,
          'width': clip.width,
          'sourceHeight': clip.height,
          'keepAudio': keepAudio,
          'hevc': outputOptions['Codec'] == 'HEVC',
          'fps': int.tryParse(
            outputOptions['Frame rate']?.split(' ').first ?? '',
          ),
          if (trimRange != null) 'startMs': trimRange.start.round(),
          if (trimRange != null) 'endMs': trimRange.end.round(),
        });
        if (!mounted || data == null) return;
        final output = _DeviceExport(
          clip,
          data['id']! as String,
          data['bytes']! as int,
        );
        currentDeviceExports.add(output);
        deviceHistory.insert(0, output);
      }
      if (mounted && !deviceCancelled) open('result');
    } on PlatformException catch (error) {
      if (mounted && !deviceCancelled) {
        setState(() {
          deviceMessage = error.message;
          screen = currentDeviceExports.isEmpty ? 'error' : 'result';
        });
      }
    } finally {
      timer.cancel();
      if (mounted) {
        setState(() {
          deviceBusy = false;
          if (deviceCancelled) {
            screen = clips.length > 1 ? 'batch' : 'compression';
          }
        });
      }
    }
  }

  Future<void> exportDeviceVideo(
    _DeviceExport export, {
    required bool share,
  }) async {
    try {
      final saved = await _media.invokeMethod<Object>(
        share ? 'share' : 'save',
        {'id': export.id, 'name': export.name},
      );
      if (!share && saved == true && mounted) {
        notifyDevice('Compressed video saved.');
      }
    } on PlatformException catch (error) {
      if (mounted) {
        notifyDevice(error.message ?? 'The video could not be exported.');
      }
    }
  }

  void notifyDevice(String text) =>
      rootMessenger.currentState?.showSnackBar(SnackBar(content: Text(text)));

  Widget deviceClipRow(_DeviceClip clip, {Widget? trailing}) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: clip.thumbnail == null
        ? const Icon(Icons.video_file_outlined)
        : ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Image.memory(
              clip.thumbnail!,
              width: 56,
              height: 43,
              fit: BoxFit.cover,
            ),
          ),
    title: Text(clip.name, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(clip.details),
    trailing: trailing,
  );

  List<Widget> deviceContent(BuildContext context) {
    final clip = deviceClips.firstOrNull;
    final accents = LearnerAccents.of(context);
    switch (screen) {
      case 'home':
      case 'dark':
      case 'selection':
        return [
          _StudioPanel(
            background: accents.band,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.video_file_outlined,
                  size: 71,
                  color: accents.bandInk,
                ),
                const SizedBox(height: 13),
                Text(
                  'Choose one or more videos to compress on this device.',
                  style: TextStyle(color: accents.bandInk),
                  textAlign: TextAlign.center,
                ),
                action(
                  'Select videos',
                  pickingDevice ? null : () => pickDeviceVideos(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _StudioPanel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: row(
              'History',
              'Exports saved in the app',
              Icons.history,
              'history',
            ),
          ),
          const VideoBanner(history: false),
        ];
      case 'compression':
        if (clip == null) {
          return [action('Select videos', () => pickDeviceVideos())];
        }
        return [
          _StudioPanel(child: deviceClipRow(clip)),
          const SizedBox(height: 14),
          for (final (name, note) in [
            ('Smaller file', '480p · Smaller uploads'),
            ('Balanced', '720p · Everyday sharing'),
            ('Higher quality', '1080p · Finer detail'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _StudioPanel(
                background: preset == name ? accents.blueSurface : null,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  selected: preset == name,
                  title: Text(name),
                  subtitle: Text(note),
                  trailing: Icon(
                    preset == name
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                  ),
                  onTap: () => setState(() {
                    preset = name;
                    outputOptions.remove('Resolution');
                  }),
                ),
              ),
            ),
          row(
            'Advanced settings',
            'Resolution, codec and audio',
            Icons.settings_outlined,
            'advanced',
          ),
          row(
            'Trim video',
            'Choose the start and end',
            Icons.content_cut,
            'trim',
          ),
        ];
      case 'advanced':
        return [
          if (clip != null) _StudioPanel(child: deviceClipRow(clip)),
          const SizedBox(height: 13),
          _StudioPanel(
            child: Column(
              children: [
                option('Resolution', [
                  '${deviceHeight}p',
                  ...[
                    '480p',
                    '720p',
                    '1080p',
                  ].where((item) => item != '${deviceHeight}p'),
                ]),
                option('Codec', ['H.264', 'HEVC']),
                option('Frame rate', ['Original', '30 fps', '24 fps']),
                SwitchListTile(
                  title: const Text('Keep original audio'),
                  value: keepAudio,
                  onChanged: (value) => setState(() => keepAudio = value),
                ),
              ],
            ),
          ),
          action('Done', () => open('compression')),
        ];
      case 'trim':
        if (clip == null) {
          return [action('Select videos', () => pickDeviceVideos())];
        }
        final range = deviceTrim ?? RangeValues(0, clip.durationMs.toDouble());
        return [
          _StudioPanel(child: deviceClipRow(clip)),
          const SizedBox(height: 14),
          _StudioPanel(
            child: Column(
              children: [
                _StudioHeading(
                  'Trim range',
                  detail: _mediaTime((range.end - range.start).round()),
                ),
                RangeSlider(
                  values: range,
                  max: clip.durationMs.toDouble(),
                  labels: RangeLabels(
                    _mediaTime(range.start.round()),
                    _mediaTime(range.end.round()),
                  ),
                  onChanged: (value) => setState(() => deviceTrim = value),
                ),
                Text(
                  '${_mediaTime(range.start.round())} – ${_mediaTime(range.end.round())}',
                ),
              ],
            ),
          ),
          action(
            'Apply trim',
            range.end.round() <= range.start.round()
                ? null
                : () => open('compression'),
          ),
        ];
      case 'batch':
        return [
          _StudioHeading('Queue', detail: '${deviceClips.length} videos'),
          for (final item in deviceClips)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _StudioPanel(
                child: deviceClipRow(
                  item,
                  trailing: IconButton(
                    tooltip: 'Remove ${item.name}',
                    onPressed: () => setState(
                      () => deviceClips = deviceClips
                          .where((video) => video.uri != item.uri)
                          .toList(),
                    ),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
            ),
          TextButton.icon(
            onPressed: pickingDevice
                ? null
                : () => pickDeviceVideos(append: true),
            icon: const Icon(Icons.add),
            label: const Text('Add videos'),
          ),
          action(
            'Compress batch',
            deviceClips.isEmpty ? null : encodeDeviceVideos,
          ),
        ];
      case 'processing':
        return [
          _StudioPanel(
            background: accents.blueSurface,
            child: Column(
              children: [
                CircularProgressIndicator(
                  value: deviceProgress == null ? null : deviceProgress! / 100,
                ),
                const SizedBox(height: 14),
                Text(
                  deviceProgress == null
                      ? 'Preparing video'
                      : '$deviceProgress%',
                ),
                if (deviceClips.isNotEmpty)
                  Text('${deviceJobIndex + 1} of ${deviceClips.length}'),
              ],
            ),
          ),
          TextButton(
            onPressed: deviceCancelled
                ? null
                : () {
                    setState(() => deviceCancelled = true);
                    unawaited(_media.invokeMethod<void>('cancel'));
                  },
            child: const Text('Cancel'),
          ),
        ];
      case 'result':
      case 'compare':
        return [
          if (deviceMessage != null) intro(deviceMessage!),
          for (final item in currentDeviceExports)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _StudioPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StudioHeading(item.name),
                    const SizedBox(height: 8),
                    Text('Original  ${_fileSize(item.clip.bytes)}'),
                    Text('Compressed  ${_fileSize(item.bytes)}'),
                    if (item.clip.bytes > item.bytes)
                      Text(
                        '${_fileSize(item.clip.bytes - item.bytes)} saved',
                        style: TextStyle(
                          color: accents.blueInk,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    if (item.clip.bytes > 0 && item.clip.bytes <= item.bytes)
                      const Text(
                        'This output is not smaller than the original.',
                      ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () =>
                              exportDeviceVideo(item, share: false),
                          icon: const Icon(Icons.save_alt),
                          label: const Text('Save video'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => exportDeviceVideo(item, share: true),
                          icon: const Icon(Icons.share_outlined),
                          label: const Text('Share'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => playDeviceVideo(item),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Play compressed'),
                        ),
                        if (item.clip.uri.isNotEmpty)
                          TextButton(
                            onPressed: () =>
                                playDeviceVideo(item, original: true),
                            child: const Text('Play original'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          action(
            'Compress another video',
            pickingDevice ? null : () => pickDeviceVideos(),
          ),
        ];
      case 'history':
      case 'empty':
        return [
          if (deviceHistory.isEmpty)
            intro('Your completed exports will appear here.'),
          for (final item in deviceHistory)
            ListTile(
              leading: const Icon(Icons.video_file_outlined),
              title: Text(item.name),
              subtitle: Text(_fileSize(item.bytes)),
              trailing: IconButton(
                tooltip: 'Delete ${item.name} from history',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialog) => AlertDialog(
                      title: const Text('Delete local export?'),
                      content: Text(item.name),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialog, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(dialog, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && mounted) {
                    await deleteDeviceExport(item);
                  }
                },
              ),
              onTap: () => setState(() {
                currentDeviceExports
                  ..clear()
                  ..add(item);
                deviceMessage = null;
                screen = 'result';
              }),
            ),
          const VideoBanner(history: true),
        ];
      case 'error':
        return [
          intro(deviceMessage ?? 'The selected video could not be processed.'),
          action(
            'Choose another video',
            pickingDevice ? null : () => pickDeviceVideos(),
          ),
        ];
      case 'premium':
        return [devicePremium(context)];
      case 'settings':
        return [...studioSettings(context), const VideoAdPrivacy()];
      default:
        return studioScreen(context) ?? [];
    }
  }

  Widget devicePremium(BuildContext context) => ListenableBuilder(
    listenable: purchases,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StudioPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'One-time purchase',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text('Remove ads with Pro. Google Play handles payment.'),
              if (purchases.product != null) Text(purchases.product!.price),
              if (purchases.premium) const Text('Pro is active.'),
              if (purchases.loading) const LinearProgressIndicator(),
              if (purchases.message != null) Text(purchases.message!),
              if (!Purchases.enabled)
                const Text('Pro is currently unavailable.'),
            ],
          ),
        ),
        action(
          'Buy Pro',
          purchases.product == null || purchases.busy || purchases.premium
              ? null
              : purchases.buy,
        ),
        OutlinedButton(
          onPressed: Purchases.enabled && !purchases.busy
              ? purchases.restore
              : null,
          child: const Text('Restore purchases'),
        ),
      ],
    ),
  );

  List<Widget>? studioScreen(BuildContext context) => switch (screen) {
    'selection' => studioPicker(context),
    'advanced' => studioAdvanced(context),
    'trim' => studioTrim(context),
    'batch' => studioBatch(context),
    'compare' => studioCompare(context),
    'history' => studioHistory(context),
    'premium' => studioPremium(context),
    'settings' => studioSettings(context),
    'error' => studioStatus(context, failed: true),
    'empty' => studioStatus(context, failed: false),
    _ => null,
  };

  List<Widget> studioPicker(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accents = LearnerAccents.of(context);
    return [
      TextField(
        onChanged: (value) =>
            setState(() => pickerQuery = value.trim().toLowerCase()),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          labelText: 'Search sample videos',
          filled: true,
          fillColor: colors.surface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      const SizedBox(height: 16),
      _StudioHeading('Sample library', detail: '${selected.length} selected'),
      const SizedBox(height: 8),
      for (final clip in _SampleClip.clips.where(
        (clip) => clip.name.toLowerCase().contains(pickerQuery),
      ))
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: _StudioPanel(
            background: selected.contains(clip.name)
                ? accents.blueSurface
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              secondary: _ClipThumbnail(clip: clip),
              title: Text(
                clip.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(clip.details),
              value: selected.contains(clip.name),
              onChanged: (value) => setState(() {
                if (value == true) {
                  selected.add(clip.name);
                } else {
                  selected.remove(clip.name);
                }
              }),
            ),
          ),
        ),
      if (!_SampleClip.clips.any(
        (clip) => clip.name.toLowerCase().contains(pickerQuery),
      ))
        intro('No sample videos match that search.'),
      action(
        'Continue',
        selected.isEmpty
            ? null
            : () {
                FocusManager.instance.primaryFocus?.unfocus();
                if (selected.length > 1) {
                  queuedClips
                    ..clear()
                    ..addAll(selected);
                }
                open(selected.length == 1 ? 'compression' : 'batch');
              },
      ),
    ];
  }

  List<Widget> studioAdvanced(BuildContext context) {
    return [
      _StudioPanel(
        child: _ClipRow(
          clip: activeClip,
          detail: 'Input · ${activeClip.details}',
        ),
      ),
      const SizedBox(height: 17),
      const _StudioHeading('Video output'),
      const SizedBox(height: 8),
      _StudioPanel(
        child: Column(
          children: [
            option('Resolution', ['720p', '1080p', '480p']),
            const Divider(height: 1),
            option('Codec', ['H.264', 'HEVC']),
            const Divider(height: 1),
            option('Frame rate', ['Original', '30 fps', '24 fps']),
          ],
        ),
      ),
      const SizedBox(height: 17),
      const _StudioHeading('Audio'),
      const SizedBox(height: 8),
      _StudioPanel(
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Keep original audio'),
          secondary: Icon(
            keepAudio ? Icons.volume_up_outlined : Icons.volume_off_outlined,
          ),
          value: keepAudio,
          onChanged: (value) => setState(() => keepAudio = value),
        ),
      ),
      action('Done', () => open('compression')),
    ];
  }

  List<Widget> studioTrim(BuildContext context) {
    final accents = LearnerAccents.of(context);
    final duration = (trim.end - trim.start).round();
    return [
      _ClipHero(clip: activeClip, caption: activeClip.name, height: 184),
      const SizedBox(height: 16),
      _StudioHeading('Trim range', detail: '${duration}s selected'),
      const SizedBox(height: 8),
      _StudioPanel(
        child: Column(
          children: [
            _Timeline(clip: activeClip, selection: trim),
            RangeSlider(
              values: trim,
              max: 42,
              divisions: 42,
              activeColor: accents.blue,
              labels: RangeLabels(
                '${trim.start.round()} s',
                '${trim.end.round()} s',
              ),
              onChanged: (value) => setState(() => trim = value),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _TrimTime('Start', trim.start.round()),
                _TrimTime('End', trim.end.round()),
              ],
            ),
          ],
        ),
      ),
      action('Apply trim', duration == 0 ? null : () => open('compression')),
    ];
  }

  List<Widget> studioBatch(BuildContext context) {
    final clips = batchClips.toList();
    return [
      _StudioHeading(
        'Queue',
        detail: '${clips.length} ${clips.length == 1 ? 'video' : 'videos'}',
      ),
      const SizedBox(height: 8),
      if (clips.isEmpty) intro('Choose videos to start a batch.'),
      for (final clip in clips)
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: _StudioPanel(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: _ClipRow(
              clip: clip,
              detail: '${clip.size} · Ready',
              trailing: IconButton(
                tooltip: 'Remove ${clip.name}',
                onPressed: () => setState(() {
                  queuedClips.remove(clip.name);
                  selected.remove(clip.name);
                }),
                icon: const Icon(Icons.close),
              ),
            ),
          ),
        ),
      TextButton.icon(
        onPressed: () => open('selection'),
        icon: const Icon(Icons.add),
        label: const Text('Add videos'),
      ),
      _StudioPanel(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: row('Batch preset', preset, Icons.tune, 'compression'),
      ),
      action(
        'Compress batch',
        clips.isEmpty ? null : () => startEncoding(batch: true),
      ),
    ];
  }

  List<Widget> studioCompare(BuildContext context) {
    final displayOriginal = comparison == 0;
    return [
      SegmentedButton<int>(
        segments: const [
          ButtonSegment(value: 0, label: Text('Original')),
          ButtonSegment(value: 1, label: Text('Compressed')),
        ],
        selected: {comparison},
        onSelectionChanged: (value) =>
            setState(() => comparison = value.single),
      ),
      const SizedBox(height: 12),
      AnimatedSwitcher(
        duration: _motionTime(context, 220),
        child: _ClipHero(
          key: ValueKey(comparison),
          clip: activeClip,
          height: 176,
          caption: displayOriginal ? 'Original sample' : 'Compressed sample',
        ),
      ),
      const SizedBox(height: 15),
      _SavingsPreview(input: sampleInput, output: sampleOutput),
      const SizedBox(height: 10),
      _StudioPanel(
        child: Row(
          children: [
            Icon(displayOriginal ? Icons.movie_outlined : Icons.compress),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                displayOriginal
                    ? activeClip.details
                    : 'Sample export · ${formatMb(sampleOutput)}',
              ),
            ),
          ],
        ),
      ),
      action('Back to result', () => open('result')),
    ];
  }

  List<Widget> studioHistory(BuildContext context) {
    return [
      const _StudioHeading('Recent exports', detail: '2 samples'),
      const SizedBox(height: 9),
      for (final clip in _SampleClip.clips.take(2))
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: _StudioPanel(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: _ClipRow(
              clip: clip,
              detail: clip == _SampleClip.coast
                  ? '26.8 MB · Completed'
                  : '11.4 MB · Completed',
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openHistoryResult(clip),
            ),
          ),
        ),
      TextButton(
        onPressed: () => open('empty'),
        child: const Text('Preview empty history'),
      ),
    ];
  }

  List<Widget> studioPremium(BuildContext context) {
    final accents = LearnerAccents.of(context);
    return [
      _StudioPanel(
        background: accents.band,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.workspace_premium_rounded,
              color: accents.gold,
              size: 37,
            ),
            const SizedBox(height: 10),
            Text(
              r'$6.99',
              style: TextStyle(
                color: accents.bandInk,
                fontSize: 43,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Lifetime access · Sample US price',
              style: TextStyle(color: accents.bandInk),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      _StudioPanel(
        child: Column(
          children: [
            for (final (icon, text, detail) in const [
              (
                Icons.movie_filter_outlined,
                'Ad-free workspace',
                'Compress without ad interruptions',
              ),
              (
                Icons.video_library_outlined,
                'Larger batch queues',
                'Process more clips together',
              ),
              (Icons.tune, 'Advanced output controls', 'Fine-tune your export'),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(icon, color: accents.blueInk),
                title: Text(
                  text,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(detail),
              ),
          ],
        ),
      ),
      action('Get lifetime Pro', null),
      const Center(
        child: Text('Checkout and restore are unavailable in this preview.'),
      ),
    ];
  }

  List<Widget> studioSettings(BuildContext context) {
    return [
      const _StudioHeading('Appearance'),
      const SizedBox(height: 8),
      _StudioPanel(
        child: Wrap(
          spacing: 8,
          runSpacing: 7,
          children: [
            for (final (value, icon, label) in const [
              (ThemeMode.system, Icons.brightness_auto_outlined, 'System'),
              (ThemeMode.light, Icons.light_mode_outlined, 'Light'),
              (ThemeMode.dark, Icons.dark_mode_outlined, 'Dark'),
            ])
              ChoiceChip(
                avatar: Icon(icon, size: 17),
                label: Text(label),
                selected: mode == value,
                onSelected: (_) => setState(() => mode = value),
              ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      const _StudioHeading('Privacy'),
      const SizedBox(height: 8),
      const _StudioPanel(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.phonelink_lock_outlined),
          title: Text('On-device processing'),
          subtitle: Text(
            'The production design keeps video files on your device.',
          ),
        ),
      ),
      const SizedBox(height: 18),
      _StudioPanel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: row(
          'Video Compressor Pro',
          'Lifetime upgrade preview',
          Icons.workspace_premium_outlined,
          'premium',
        ),
      ),
    ];
  }

  List<Widget> studioStatus(BuildContext context, {required bool failed}) {
    final colors = Theme.of(context).colorScheme;
    final accents = LearnerAccents.of(context);
    return [
      _StudioPanel(
        background: failed
            ? Color.alphaBlend(
                colors.error.withValues(alpha: .08),
                colors.surface,
              )
            : accents.blueSurface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Icon(
                failed
                    ? Icons.broken_image_outlined
                    : Icons.video_library_outlined,
                size: 53,
                color: failed ? colors.error : accents.blueInk,
              ),
            ),
            const SizedBox(height: 14),
            intro(
              failed
                  ? 'This sample clip could not be opened. Select it again or pick another video.'
                  : 'Your completed exports will appear here.',
            ),
            action(
              failed ? 'Choose another video' : 'Select a video',
              () => open('selection'),
            ),
            if (failed)
              TextButton(
                onPressed: () => open('home'),
                child: const Text('Back to home'),
              ),
          ],
        ),
      ),
    ];
  }

  List<Widget> content(BuildContext context) {
    if (!widget.previewMode) return deviceContent(context);
    if (studio) {
      final page = studioScreen(context);
      if (page != null) return page;
    }
    final c = Theme.of(context).colorScheme;
    switch (screen) {
      case 'selection':
        return [
          intro('Choose a sample clip to preview the selection flow.'),
          for (final item in [
            'Coast walk.mp4',
            'City dusk.mp4',
            'Studio test.mov',
          ])
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              secondary: studio && item == 'Coast walk.mp4'
                  ? const SizedBox(width: 63, child: _CoastFrame(height: 46))
                  : null,
              title: Text(item),
              subtitle: Text(
                item.startsWith('Coast') ? '1080p · 84.2 MB' : '720p · 36.8 MB',
              ),
              value: selected.contains(item),
              onChanged: (value) => setState(
                () =>
                    value == true ? selected.add(item) : selected.remove(item),
              ),
            ),
          action(
            'Continue',
            selected.isEmpty
                ? null
                : () => open(selected.length == 1 ? 'compression' : 'batch'),
          ),
        ];
      case 'compression':
        if (studio) return studioCompression(context);
        return [
          fileRow('Coast walk.mp4', '1080p · 00:42 · 84.2 MB'),
          const SizedBox(height: 12),
          for (final item in ['Smaller file', 'Balanced', 'Higher quality'])
            ListTile(
              selected: preset == item,
              selectedTileColor: c.primaryContainer,
              title: Text(item),
              trailing: Icon(
                preset == item ? Icons.check_circle : Icons.circle_outlined,
              ),
              onTap: () => setState(() => preset = item),
            ),
          const Divider(height: 24),
          row(
            'Advanced settings',
            'Resolution, codec and audio',
            Icons.tune,
            'advanced',
          ),
          row(
            'Trim video',
            'Choose the start and end',
            Icons.content_cut,
            'trim',
          ),
          action('Compress video', () => open('processing')),
        ];
      case 'advanced':
        return [
          fileRow('Coast walk.mp4', 'MP4 · H.264 · 30 fps'),
          option('Resolution', ['720p', '1080p', '480p']),
          option('Codec', ['H.264', 'HEVC']),
          option('Frame rate', ['Original', '30 fps', '24 fps']),
          SwitchListTile(
            title: const Text('Keep audio'),
            value: keepAudio,
            onChanged: (v) => setState(() => keepAudio = v),
          ),
          action('Done', () => open('compression')),
        ];
      case 'trim':
        return [
          preview('Coast walk.mp4'),
          const SizedBox(height: 15),
          RangeSlider(
            values: trim,
            max: 42,
            divisions: 42,
            labels: RangeLabels(
              '${trim.start.round()} s',
              '${trim.end.round()} s',
            ),
            onChanged: (v) => setState(() => trim = v),
          ),
          Text('Start ${trim.start.round()} s  ·  End ${trim.end.round()} s'),
          action('Apply trim', () => open('compression')),
        ];
      case 'batch':
        return [
          intro('Review the queue before starting.'),
          fileRow('Coast walk.mp4', '84.2 MB · Ready'),
          fileRow('City dusk.mp4', '36.8 MB · Ready'),
          row(
            'Compression settings',
            'Balanced · 720p',
            Icons.tune,
            'compression',
          ),
          action('Compress batch', () => open('processing')),
        ];
      case 'processing':
        if (studio) {
          return [
            _EncodingPreview(batch: encodingBatch),
            const SizedBox(height: 12),
            if (encodingBatch)
              for (final clip in batchClips)
                _ClipRow(clip: clip, detail: clip.details)
            else
              _ClipRow(clip: activeClip, detail: activeClip.details),
            action('Preview result', () => open('result')),
            TextButton(
              onPressed: () => open(encodingBatch ? 'batch' : 'compression'),
              child: const Text('Cancel'),
            ),
          ];
        }
        return [
          fileRow('Coast walk.mp4', 'Encoding sample · 1 of 1'),
          const SizedBox(height: 36),
          Text(
            '62%',
            style: TextStyle(
              fontSize: 52,
              color: c.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const LinearProgressIndicator(value: .62, minHeight: 8),
          const SizedBox(height: 14),
          intro('Preview of an active compression job.'),
          action('Preview result', () => open('result')),
          TextButton(
            onPressed: () => open('compression'),
            child: const Text('Cancel'),
          ),
        ];
      case 'result':
        return [
          if (studio && encodingBatch)
            _StudioPanel(
              child: Column(
                children: [
                  const _StudioHeading('Completed sample batch'),
                  for (final clip in batchClips)
                    _ClipRow(
                      clip: clip,
                      detail: formatMb(clip.sizes[presetIndex]),
                    ),
                ],
              ),
            )
          else if (studio)
            _ClipHero(clip: activeClip, caption: activeClip.name)
          else
            preview('Coast walk.mp4'),
          const SizedBox(height: 18),
          if (studio)
            _SavingsPreview(
              input: encodingBatch ? batchSizeAt(0) : sampleInput,
              output: encodingBatch ? batchSizeAt(presetIndex) : sampleOutput,
            )
          else
            stats(c),
          if (!studio || !encodingBatch)
            row(
              'Before & after',
              'Compare sample output',
              Icons.compare_arrows,
              'compare',
            ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => showExportPreview(context),
                icon: const Icon(Icons.save_alt),
                label: const Text('Save video'),
              ),
              OutlinedButton.icon(
                onPressed: () => showExportPreview(context),
                icon: const Icon(Icons.share_outlined),
                label: const Text('Share'),
              ),
            ],
          ),
          TextButton(
            onPressed: () => open('selection'),
            child: const Text('Compress another video'),
          ),
        ];
      case 'compare':
        return [
          preview('Sample comparison'),
          const SizedBox(height: 18),
          if (studio)
            _SavingsPreview(input: sampleInput, output: sampleOutput)
          else
            stats(c),
          fileRow('Original', '1080p · H.264 · 84.2 MB'),
          fileRow('Compressed', '720p · H.264 · 26.8 MB'),
          action('Back to result', () => open('result')),
        ];
      case 'history':
        return [
          row(
            'Coast walk.mp4',
            '26.8 MB · Sample result',
            Icons.video_file_outlined,
            'result',
          ),
          row(
            'City dusk.mp4',
            '11.4 MB · Sample result',
            Icons.video_file_outlined,
            'result',
          ),
          TextButton(
            onPressed: () => open('empty'),
            child: const Text('Preview empty history'),
          ),
        ];
      case 'premium':
        return [
          intro('Lifetime access with a one-time purchase.'),
          for (final feature in [
            'Ad-free workspace',
            'Larger batch queues',
            'Advanced output controls',
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.check, color: c.primary),
              title: Text(feature),
            ),
          const SizedBox(height: 16),
          const Text(
            r'$6.99',
            style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
          ),
          intro(
            'Illustrative US price. Checkout is unavailable in this preview.',
          ),
          action('Get lifetime Pro', null),
          const Center(
            child: Text('Restore purchase · unavailable in preview'),
          ),
        ];
      case 'settings':
        return [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.contrast),
            title: const Text('Appearance'),
            trailing: DropdownButton<ThemeMode>(
              value: mode,
              items: [
                for (final e in ThemeMode.values)
                  DropdownMenuItem(value: e, child: Text(e.name)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => mode = value);
              },
            ),
          ),
          row(
            'Video Compressor Pro',
            'Lifetime upgrade preview',
            Icons.workspace_premium_outlined,
            'premium',
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.privacy_tip_outlined),
            title: Text('Media processing'),
            subtitle: Text(
              'The production design keeps videos on this device.',
            ),
          ),
        ];
      case 'error':
        return [
          Icon(Icons.error_outline, size: 49, color: c.error),
          intro(
            'This sample represents a clip Android can no longer open. Choose it again or select another video.',
          ),
          action('Choose another video', () => open('selection')),
        ];
      case 'empty':
        return [
          Icon(Icons.history, size: 49, color: c.primary),
          intro(
            'Compressed videos will appear here after you finish your first export.',
          ),
          action('Select a video', () => open('selection')),
        ];
      default:
        if (studio) return studioHome(context);
        final dashboard = widget.concept == 'b';
        final compact = widget.concept == 'c';
        return [
          if (!compact)
            preview(
              dashboard ? 'Media workspace' : 'Video stays on your device',
            ),
          if (!compact) const SizedBox(height: 18),
          intro('Choose a video, set the output size, and preview the result.'),
          action('Select videos', () => open('selection')),
          if (dashboard)
            Row(
              children: [
                Expanded(
                  child: row(
                    'Batch queue',
                    '2 samples',
                    Icons.video_library_outlined,
                    'batch',
                  ),
                ),
                Expanded(
                  child: row('History', '2 results', Icons.history, 'history'),
                ),
              ],
            )
          else
            row(
              'Batch compression',
              'Preview the video queue',
              Icons.video_library_outlined,
              'batch',
            ),
          row(
            'Recent result',
            'Coast walk.mp4 · 26.8 MB',
            Icons.history,
            'result',
          ),
        ];
    }
  }

  List<Widget> studioHome(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accents = LearnerAccents.of(context);
    final dark = colors.brightness == Brightness.dark;
    return [
      _StudioPanel(
        background: accents.band,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _CoastFrame(
              height: 192,
              footer: _PreviewLabel(
                'Sample clip · 00:42',
                icon: Icons.movie_outlined,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(7, 15, 7, 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Compress a video',
                    style: TextStyle(
                      color: accents.bandInk,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Reduce file size on your device.',
                    style: TextStyle(color: accents.bandInk),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () => open('selection'),
                        style: FilledButton.styleFrom(
                          backgroundColor: dark
                              ? colors.primary
                              : colors.primaryContainer,
                          foregroundColor: dark
                              ? colors.onPrimary
                              : colors.onPrimaryContainer,
                        ),
                        child: const Text('Select videos'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      _StudioPanel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: row(
          'Batch compression',
          'Compress multiple clips',
          Icons.video_library_outlined,
          'batch',
        ),
      ),
      const SizedBox(height: 20),
      Text(
        'Recent result',
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      _StudioPanel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const SizedBox(width: 49, child: _CoastFrame(height: 43)),
          title: const Text('Coast walk.mp4'),
          subtitle: const Text('26.8 MB · Sample result'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => openHistoryResult(_SampleClip.coast),
        ),
      ),
    ];
  }

  List<Widget> studioCompression(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accents = LearnerAccents.of(context);
    const presets = [
      ('Smaller file', '480p · Smaller uploads', Icons.compress),
      ('Balanced', '720p · Everyday sharing', Icons.tune),
      ('Higher quality', '1080p · Finer detail', Icons.high_quality_outlined),
    ];
    final estimate = formatMb(sampleOutput);
    return [
      _ClipHero(
        clip: activeClip,
        height: 125,
        caption: '${activeClip.name} · ${activeClip.size}',
      ),
      const SizedBox(height: 14),
      for (final (name, details, icon) in presets)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AnimatedContainer(
            duration: _motionTime(context, 200),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: preset == name ? accents.blueSurface : colors.surface,
              border: Border.all(
                color: preset == name ? accents.blue : colors.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Semantics(
                selected: preset == name,
                child: ListTile(
                  leading: Icon(icon, color: accents.blue),
                  title: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(details),
                  trailing: Icon(
                    preset == name
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: accents.blueInk,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  onTap: () => setState(() => preset = name),
                ),
              ),
            ),
          ),
        ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: AnimatedSwitcher(
          duration: _motionTime(context, 160),
          child: Text(
            'Estimated output  ·  $estimate',
            key: ValueKey(estimate),
            style: TextStyle(
              color: accents.blueInk,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      row(
        'Advanced settings',
        'Resolution, codec and audio',
        Icons.settings_outlined,
        'advanced',
      ),
      row('Trim video', 'Choose the start and end', Icons.content_cut, 'trim'),
    ];
  }

  void showExportPreview(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This preview uses sample data.')),
    );
  }

  Widget intro(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: const TextStyle(fontSize: 15, height: 1.45)),
  );

  Widget action(String label, VoidCallback? callback) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 13),
    child: SizedBox(
      height: 52,
      child: FilledButton(onPressed: callback, child: Text(label)),
    ),
  );

  Widget row(String title, String detail, IconData icon, String target) =>
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(detail),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => open(target),
      );

  Widget fileRow(String title, String detail) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.video_file_outlined),
    title: Text(title),
    subtitle: Text(detail),
  );

  Widget option(String label, List<String> options) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: DropdownButton<String>(
      value: outputOptions[label] ?? options.first,
      items: [
        for (final item in options)
          DropdownMenuItem(value: item, child: Text(item)),
      ],
      onChanged: (value) {
        if (value != null) setState(() => outputOptions[label] = value);
      },
    ),
  );

  Widget preview(String label) => studio
      ? _CoastFrame(footer: _PreviewLabel(label, icon: Icons.movie_outlined))
      : Builder(
          builder: (context) {
            final c = Theme.of(context).colorScheme;
            return Container(
              height: widget.concept == 'c' ? 122 : 159,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.primaryContainer,
                borderRadius: BorderRadius.circular(
                  widget.concept == 'c' ? 9 : 18,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomPaint(
                      size: const Size(double.infinity, 40),
                      painter: FramePainter(c.primary),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: c.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          },
        );

  Widget stats(ColorScheme c) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: c.primaryContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '84.2 MB  →  26.8 MB',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        SizedBox(height: 4),
        Text('57.4 MB saved in this sample'),
      ],
    ),
  );
}

class FramePainter extends CustomPainter {
  FramePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: .22);
    for (var i = 0; i < 8; i++) {
      final width = size.width / 8;
      final height = size.height * (.3 + ((i * 7) % 9) / 15);
      final frame = Rect.fromLTWH(
        i * width + 3,
        (size.height - height) / 2,
        width - 6,
        height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(frame, const Radius.circular(4)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(FramePainter oldDelegate) => oldDelegate.color != color;
}
