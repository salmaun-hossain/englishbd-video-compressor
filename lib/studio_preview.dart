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
  const _EncodingPreview();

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
            const Text(
              'Encoding sample video',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800),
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
  const _SavingsPreview();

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
                '57.4 MB saved',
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
            size: '84.2 MB',
            fraction: 1,
            color: colors.outline,
          ),
          const SizedBox(height: 12),
          _SizeBar(
            label: 'Compressed',
            size: '26.8 MB',
            fraction: 26.8 / 84.2,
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
