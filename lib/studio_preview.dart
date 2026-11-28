part of 'main.dart';

class _StudioPanel extends StatelessWidget {
  const _StudioPanel({
    required this.child,
    this.background,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final Color? background;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: background ?? colors.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

Duration _motionTime(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);

class _CoastFrame extends StatelessWidget {
  const _CoastFrame({this.height = 156, this.footer});
  final double height;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: height >= 125 ? 1.06 : 1, end: 1),
              duration: _motionTime(context, 650),
              curve: Curves.easeOutCubic,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Image.asset(
                'assets/preview/coast.jpg',
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (context, _, _) => const ColoredBox(
                  color: Color(0xff24423c),
                  child: Icon(
                    Icons.landscape_outlined,
                    color: Colors.white54,
                    size: 32,
                  ),
                ),
              ),
            ),
            if (footer != null) ...[
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xdb081d17)],
                  ),
                ),
              ),
              Positioned(left: 14, right: 14, bottom: 11, child: footer!),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreviewLabel extends StatelessWidget {
  const _PreviewLabel(this.text, {this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) ...[
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 6),
      ],
      Flexible(
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

class _EncodingPreview extends StatelessWidget {
  const _EncodingPreview({required this.batch});
  final bool batch;

  @override
  Widget build(BuildContext context) {
    final accents = LearnerAccents.of(context);
    return _StudioPanel(
      background: accents.blueSurface,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: .62),
        duration: _motionTime(context, 850),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) => Column(
          children: [
            SizedBox.square(
              dimension: 142,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    color: accents.blue,
                    backgroundColor: accents.blue.withValues(alpha: .18),
                    semanticsLabel: 'Sample encoding progress',
                  ),
                  Center(
                    child: Text(
                      '${(progress * 100).round()}%',
                      style: TextStyle(
                        color: accents.blueInk,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [ui.FontFeature.tabularFigures()],
                        fontSize: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              batch ? 'Encoding sample batch' : 'Encoding sample video',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'On-device processing preview',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SavingsPreview extends StatelessWidget {
  const _SavingsPreview({required this.input, required this.output});
  final double input;
  final double output;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accents = LearnerAccents.of(context);
    return _StudioPanel(
      background: Color.alphaBlend(
        accents.gold.withValues(alpha: .14),
        colors.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: accents.gold,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                '${(input - output).toStringAsFixed(1)} MB saved',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: accents.goldInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 17),
          _SizeBar(
            label: 'Original',
            size: '${input.toStringAsFixed(1)} MB',
            fraction: 1,
            color: colors.outline,
          ),
          const SizedBox(height: 12),
          _SizeBar(
            label: 'Compressed',
            size: '${output.toStringAsFixed(1)} MB',
            fraction: output / input,
            color: colors.primary,
          ),
        ],
      ),
    );
  }
}

class _SizeBar extends StatelessWidget {
  const _SizeBar({
    required this.label,
    required this.size,
    required this.fraction,
    required this.color,
  });
  final String label;
  final String size;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 2,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(size),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: fraction),
          duration: _motionTime(context, 550),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            color: color,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
            minHeight: 7,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ],
    );
  }
}

class _SampleClip {
  const _SampleClip(this.name, this.details, this.size, this.icon, this.sizes);

  final String name;
  final String details;
  final String size;
  final IconData icon;
  final List<double> sizes;

  static const coast = _SampleClip(
    'Coast walk.mp4',
    '1080p · 00:42 · 84.2 MB',
    '84.2 MB',
    Icons.landscape_outlined,
    [84.2, 18.6, 26.8, 43.1],
  );
  static const clips = [
    coast,
    _SampleClip(
      'City dusk.mp4',
      '720p · 00:42 · 36.8 MB',
      '36.8 MB',
      Icons.location_city_outlined,
      [36.8, 8.3, 11.4, 21.2],
    ),
    _SampleClip(
      'Studio test.mov',
      '1080p · 00:42 · 58.6 MB',
      '58.6 MB',
      Icons.video_camera_front_outlined,
      [58.6, 13.2, 18.8, 30.5],
    ),
  ];
}

class _ClipThumbnail extends StatelessWidget {
  const _ClipThumbnail({required this.clip});
  final _SampleClip clip;

  @override
  Widget build(BuildContext context) {
    final accents = LearnerAccents.of(context);
    return SizedBox(
      width: 52,
      height: 43,
      child: clip == _SampleClip.coast
          ? const _CoastFrame(height: 43)
          : DecoratedBox(
              decoration: BoxDecoration(
                color: accents.blueSurface,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(clip.icon, color: accents.blueInk),
            ),
    );
  }
}

class _ClipRow extends StatelessWidget {
  const _ClipRow({
    required this.clip,
    required this.detail,
    this.trailing,
    this.onTap,
  });
  final _SampleClip clip;
  final String detail;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: _ClipThumbnail(clip: clip),
    title: Text(clip.name, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(detail),
    trailing: trailing,
    onTap: onTap,
  );
}

class _ClipHero extends StatelessWidget {
  const _ClipHero({
    super.key,
    required this.clip,
    required this.caption,
    this.height = 156,
  });
  final _SampleClip clip;
  final String caption;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (clip == _SampleClip.coast) {
      return _CoastFrame(
        height: height,
        footer: _PreviewLabel(caption, icon: Icons.movie_outlined),
      );
    }
    final accents = LearnerAccents.of(context);
    return _StudioPanel(
      background: accents.band,
      child: SizedBox(
        height: height - 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(clip.icon, color: accents.bandInk, size: 38),
            const SizedBox(height: 8),
            Text(
              caption,
              style: TextStyle(color: accents.bandInk),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StudioHeading extends StatelessWidget {
  const _StudioHeading(this.title, {this.detail});
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 5,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (detail != null)
          Text(
            detail!,
            style: TextStyle(
              fontSize: 13,
              color: LearnerAccents.of(context).blueInk,
            ),
          ),
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.clip, required this.selection});
  final _SampleClip clip;
  final RangeValues selection;

  @override
  Widget build(BuildContext context) {
    final accents = LearnerAccents.of(context);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 52,
          child: LayoutBuilder(
            builder: (context, bounds) {
              final start = selection.start / 42 * bounds.maxWidth;
              final end = selection.end / 42 * bounds.maxWidth;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Row(
                    children: [
                      for (var index = 0; index < 6; index++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 2),
                            child: clip == _SampleClip.coast
                                ? Image.asset(
                                    'assets/preview/coast.jpg',
                                    fit: BoxFit.cover,
                                    alignment: Alignment(index / 3 - 1, 0),
                                  )
                                : ColoredBox(
                                    color: accents.blueSurface,
                                    child: Icon(
                                      clip.icon,
                                      color: accents.blueInk,
                                      size: 16,
                                    ),
                                  ),
                          ),
                        ),
                    ],
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: start,
                    child: const ColoredBox(color: Colors.black54),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: bounds.maxWidth - end,
                    child: const ColoredBox(color: Colors.black54),
                  ),
                  Positioned(
                    left: start,
                    top: 0,
                    bottom: 0,
                    width: end - start,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: accents.gold, width: 3),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TrimTime extends StatelessWidget {
  const _TrimTime(this.label, this.seconds);
  final String label;
  final int seconds;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label),
      Text(
        '00:${seconds.toString().padLeft(2, '0')}',
        style: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          fontFeatures: [ui.FontFeature.tabularFigures()],
        ),
      ),
    ],
  );
}
