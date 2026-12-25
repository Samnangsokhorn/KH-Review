import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/views/widgets/message_list/chat_message_visibility.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  testWidgets('cached row stops ticking off screen and resumes on return', (
    tester,
  ) async {
    final visibilityController = VisibilityDetectorController.instance;
    final previousInterval = visibilityController.updateInterval;
    visibilityController.updateInterval = Duration.zero;
    addTearDown(() => visibilityController.updateInterval = previousInterval);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final probeKey = GlobalKey<_TickProbeState>();

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            height: 100,
            child: ListView(
              controller: scroll,
              scrollCacheExtent: const ScrollCacheExtent.pixels(1000),
              children: [
                ChatMessageVisibility(
                  visibilityKey: const ValueKey('visibility'),
                  onVisibilityChanged: (_) {},
                  child: _TickProbe(key: probeKey),
                ),
                const SizedBox(height: 1000),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final probe = probeKey.currentState!;
    final visibleTicks = probe.ticks;
    await tester.pump(const Duration(milliseconds: 100));
    expect(probe.ticks, greaterThan(visibleTicks));

    scroll.jumpTo(300);
    await tester.pump();
    await tester.pump();
    final hiddenTicks = probe.ticks;
    await tester.pump(const Duration(seconds: 30));
    expect(probeKey.currentState, same(probe));
    expect(probe.ticks, hiddenTicks);
    expect(tester.binding.hasScheduledFrame, isFalse);

    scroll.jumpTo(0);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(probe.ticks, greaterThan(hiddenTicks));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _TickProbe extends StatefulWidget {
  const _TickProbe({super.key});

  @override
  State<_TickProbe> createState() => _TickProbeState();
}

class _TickProbeState extends State<_TickProbe>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  int ticks = 0;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(() => ticks++);
    controller.repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 100);
}
