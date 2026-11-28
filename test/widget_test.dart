import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show EditableText, SizedBox;

import 'package:flutter_test/flutter_test.dart';
import 'package:videocompressor/main.dart';

void main() {
  testWidgets('The preview opens the selection and compression screens', (
    tester,
  ) async {
    await tester.pumpWidget(const VideoCompressor());
    await tester.tap(find.text('Select videos'));
    await tester.pumpAndSettle();
    expect(find.text('Coast walk.mp4'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Compression'), findsOneWidget);
    expect(find.text('Compress video'), findsOneWidget);
  });
  testWidgets('Preview screens render with enlarged text on a compact phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 720);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const screens = [
      'home',
      'dark',
      'selection',
      'compression',
      'advanced',
      'trim',
      'batch',
      'processing',
      'result',
      'compare',
      'history',
      'premium',
      'settings',
      'error',
      'empty',
    ];
    for (final concept in ['a', 'b', 'c']) {
      for (final screen in screens) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          VideoCompressor(initialScreen: screen, concept: concept),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$concept/$screen');
      }
    }
  });
  testWidgets('Processing preview animates from zero to the sample progress', (
    tester,
  ) async {
    await tester.pumpWidget(const VideoCompressor(initialScreen: 'processing'));
    expect(find.text('0%'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('0%'), findsNothing);
    expect(find.text('62%'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('62%'), findsOneWidget);
  });
  testWidgets(
    'Search can filter the clip picker and restore the full library',
    (tester) async {
      await tester.pumpWidget(
        const VideoCompressor(initialScreen: 'selection'),
      );
      await tester.enterText(find.byType(EditableText), 'city');
      await tester.pumpAndSettle();
      expect(find.text('Coast walk.mp4'), findsNothing);
      expect(find.text('City dusk.mp4'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'nothing matches');
      await tester.pumpAndSettle();
      expect(find.text('No sample videos match that search.'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '');
      await tester.pumpAndSettle();
      expect(find.text('Coast walk.mp4'), findsOneWidget);
    },
  );

  testWidgets('Batch removal and comparison switch update the preview', (
    tester,
  ) async {
    await tester.pumpWidget(const VideoCompressor(initialScreen: 'batch'));
    await tester.tap(find.byTooltip('Remove City dusk.mp4'));
    await tester.pumpAndSettle();
    expect(find.text('1 video'), findsOneWidget);
    expect(find.text('City dusk.mp4'), findsNothing);
    await tester.tap(find.text('Compress batch'));
    await tester.pumpAndSettle();
    expect(find.text('Encoding sample batch'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const VideoCompressor(initialScreen: 'compare'));
    await tester.tap(find.text('Compressed').first);
    await tester.pumpAndSettle();
    expect(find.text('Compressed sample'), findsOneWidget);
  });
  testWidgets(
    'Device mode selects a real clip and shows returned byte counts',
    (tester) async {
      const channel = MethodChannel('englishbd.video_compressor/media');
      final calls = <MethodCall>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return switch (call.method) {
          'history' => <Object>[],
          'pick' => [
            {
              'uri': 'content://test/video',
              'name': 'phone-recording.mp4',
              'bytes': 1600000,
              'durationMs': 5000,
              'width': 1280,
              'height': 720,
            },
          ],
          'encode' => {'id': 'demo-export.mp4', 'bytes': 620000},
          _ => null,
        };
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(const VideoCompressor(previewMode: false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select videos'));
      await tester.pumpAndSettle();
      expect(find.text('phone-recording.mp4'), findsOneWidget);
      await tester.tap(find.text('Compress video'));
      await tester.pumpAndSettle();
      expect(find.text('Original  1.6 MB'), findsOneWidget);
      expect(find.text('Compressed  620.0 KB'), findsOneWidget);
      final encode = calls.singleWhere((call) => call.method == 'encode');
      expect(encode.arguments['uri'], 'content://test/video');
      expect(encode.arguments['inputBytes'], 1600000);
    },
  );
}
