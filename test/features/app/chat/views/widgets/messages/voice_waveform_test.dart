import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/views/widgets/messages/voice_waveform.dart';

void main() {
  const waveformSize = Size(220, 30);

  Future<CustomPainter> pumpLiveWaveform(
    WidgetTester tester,
    List<int> samples, {
    double liveRightGap = 100,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox.fromSize(
              size: waveformSize,
              child: VoiceWaveform(
                samples: samples,
                activeColor: Colors.white,
                inactiveColor: Colors.white,
                progress: 1,
                height: waveformSize.height,
                live: true,
                liveRightGap: liveRightGap,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 80));

    final paints = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .where(
          (paint) =>
              paint.painter?.runtimeType.toString() == '_VoiceWaveformPainter',
        )
        .toList();
    expect(paints, hasLength(1));
    return paints.single.painter!;
  }

  testWidgets('live waveform starts with only the recorded sample', (
    tester,
  ) async {
    final painter = await pumpLiveWaveform(tester, const [80]);
    final dynamic livePainter = painter;
    final samples = List<double>.of(livePainter.toSamples as List<double>);

    expect(samples, const [80]);
  });

  testWidgets('live waveform reserves the configured gap on the mic side', (
    tester,
  ) async {
    final painter = await pumpLiveWaveform(tester, List<int>.filled(40, 100));
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), waveformSize);
    final picture = recorder.endRecording();
    final result = await tester.runAsync(() async {
      final image = await picture.toImage(
        waveformSize.width.toInt(),
        waveformSize.height.toInt(),
      );
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return (image: image, bytes: bytes);
    });
    expect(result, isNotNull);
    final image = result!.image;
    final bytes = result.bytes;
    addTearDown(image.dispose);
    expect(bytes, isNotNull);

    int alphaAt(int x, int y) =>
        bytes!.getUint8(((y * waveformSize.width.toInt()) + x) * 4 + 3);

    final paintedColumns =
        List<int>.generate(waveformSize.width.toInt(), (x) => x).where(
          (x) => List<int>.generate(
            waveformSize.height.toInt(),
            (y) => y,
          ).any((y) => alphaAt(x, y) > 0),
        );

    expect(paintedColumns, isNotEmpty);
    expect(paintedColumns.last, inInclusiveRange(117, 119));
  });

  testWidgets('live waveform steps up from four quiet bars at each edge', (
    tester,
  ) async {
    final painter = await pumpLiveWaveform(
      tester,
      List<int>.filled(40, 100),
      liveRightGap: 10,
    );
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), waveformSize);
    final picture = recorder.endRecording();
    final result = await tester.runAsync(() async {
      final image = await picture.toImage(
        waveformSize.width.toInt(),
        waveformSize.height.toInt(),
      );
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return (image: image, bytes: bytes);
    });
    expect(result, isNotNull);
    final image = result!.image;
    final bytes = result.bytes;
    addTearDown(image.dispose);
    expect(bytes, isNotNull);

    int alphaAt(int x, int y) =>
        bytes!.getUint8(((y * waveformSize.width.toInt()) + x) * 4 + 3);
    int paintedHeightAt(int x) => List<int>.generate(
      waveformSize.height.toInt(),
      (y) => y,
    ).where((y) => alphaAt(x, y) > 0).length;

    expect(alphaAt(2, 4), 0);
    expect(alphaAt(7, 4), 0);
    expect(alphaAt(12, 4), 0);
    expect(alphaAt(17, 4), 0);
    expect(alphaAt(42, 4), greaterThan(0));
    expect(alphaAt(167, 4), greaterThan(0));
    expect(alphaAt(192, 4), 0);
    expect(alphaAt(197, 4), 0);
    expect(alphaAt(202, 4), 0);
    expect(alphaAt(207, 4), 0);

    final leftStairHeights = [22, 27, 32, 37, 42].map(paintedHeightAt).toList();
    for (var index = 1; index < leftStairHeights.length; index++) {
      expect(leftStairHeights[index], greaterThan(leftStairHeights[index - 1]));
    }

    final rightStairHeights = [
      187,
      182,
      177,
      172,
      167,
    ].map(paintedHeightAt).toList();
    for (var index = 1; index < rightStairHeights.length; index++) {
      expect(
        rightStairHeights[index],
        greaterThan(rightStairHeights[index - 1]),
      );
    }
  });
}
