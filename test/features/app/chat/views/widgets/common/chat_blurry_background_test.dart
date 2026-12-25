import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_blurry_background.dart';

void main() {
  testWidgets('supports a background-only blur surface', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 320,
          height: 120,
          child: ChatBlurryBackground(
            blurSigma: 9,
            tint: Colors.transparent,
            clipBehavior: Clip.hardEdge,
            ignorePointer: true,
          ),
        ),
      ),
    );

    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is IgnorePointer && widget.ignoring,
      ),
      findsOneWidget,
    );
    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('reuses its blur filter across size changes', (tester) async {
    Widget subject(double height) {
      return MaterialApp(
        home: SizedBox(
          width: 320,
          height: height,
          child: const ChatBlurryBackground(blurSigmaX: 8, blurSigmaY: 10),
        ),
      );
    }

    await tester.pumpWidget(subject(120));
    final filterBefore = tester.widget<BackdropFilter>(
      find.byType(BackdropFilter),
    );

    await tester.pumpWidget(subject(80));
    final filterAfter = tester.widget<BackdropFilter>(
      find.byType(BackdropFilter),
    );

    expect(identical(filterAfter.filter, filterBefore.filter), isTrue);
  });

  testWidgets('forwards backdrop behavior options', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ChatBlurryBackground(
          enabled: false,
          blendMode: BlendMode.src,
          child: SizedBox.expand(),
        ),
      ),
    );

    final backdrop = tester.widget<BackdropFilter>(find.byType(BackdropFilter));
    expect(backdrop.enabled, isFalse);
    expect(backdrop.blendMode, BlendMode.src);
  });
}
