import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'englishbd_colors.dart';

part 'studio_preview.dart';

void main() {
  final route = ui.PlatformDispatcher.instance.defaultRouteName;
  final segments = Uri.tryParse(route)?.pathSegments ?? [];
  runApp(
    VideoCompressor(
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
  });
  final String initialScreen;
  final String concept;

  @override
  State<VideoCompressor> createState() => _VideoCompressorState();
}

class _VideoCompressorState extends State<VideoCompressor> {
  late String screen = widget.initialScreen;
  late ThemeMode mode = screen == 'dark' || widget.concept == 'b'
      ? ThemeMode.dark
      : ThemeMode.light;
  String preset = 'Balanced';
  bool keepAudio = true;
  final selected = <String>{'Coast walk.mp4'};
  final outputOptions = <String, String>{};
  RangeValues trim = const RangeValues(8, 34);
  bool get studio => widget.concept == 'a';

  void open(String target) => setState(() => screen = target);

  @override
  Widget build(BuildContext context) => MaterialApp(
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
        leading: root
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
                    'Design preview • Sample data',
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
                child: action('Compress video', () => open('processing')),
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

  List<Widget> content(BuildContext context) {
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
            const _EncodingPreview(),
            const SizedBox(height: 12),
            fileRow('Coast walk.mp4', '1080p · MP4'),
            action('Preview result', () => open('result')),
            TextButton(
              onPressed: () => open('compression'),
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
          preview('Coast walk.mp4'),
          const SizedBox(height: 18),
          if (studio) const _SavingsPreview() else stats(c),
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
          if (studio) const _SavingsPreview() else stats(c),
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
          onTap: () => open('result'),
        ),
      ),
    ];
  }

  List<Widget> studioCompression(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accents = LearnerAccents.of(context);
    const presets = [
      ('Smaller file', '480p · Smaller uploads', Icons.compress, '18.6 MB'),
      ('Balanced', '720p · Everyday sharing', Icons.tune, '26.8 MB'),
      (
        'Higher quality',
        '1080p · Finer detail',
        Icons.high_quality_outlined,
        '43.1 MB',
      ),
    ];
    final estimate = presets.firstWhere((item) => item.$1 == preset).$4;
    return [
      const _CoastFrame(
        height: 125,
        footer: _PreviewLabel('Coast walk.mp4 · 84.2 MB'),
      ),
      const SizedBox(height: 14),
      for (final (name, details, icon, _) in presets)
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
