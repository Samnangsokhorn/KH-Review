import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/adaptive_chat_composer_backdrop.dart';

void main() {
  testWidgets('uses exactly one real blur and no expensive fade mask', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 320,
          height: 72,
          child: AdaptiveChatComposerBackdrop(),
        ),
      ),
    );

    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(Opacity), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is IgnorePointer && widget.ignoring,
      ),
      findsOneWidget,
    );
  });

  testWidgets('reuses the cached blur filter after resizing', (tester) async {
    Widget subject(double height) {
      return MaterialApp(
        home: SizedBox(
          width: 320,
          height: height,
          child: const AdaptiveChatComposerBackdrop(),
        ),
      );
    }

    await tester.pumpWidget(subject(72));
    final before = tester.widget<BackdropFilter>(find.byType(BackdropFilter));

    await tester.pumpWidget(subject(96));
    final after = tester.widget<BackdropFilter>(find.byType(BackdropFilter));

    expect(identical(after.filter, before.filter), isTrue);
  });

  testWidgets('uses one continuous blur with no internal clipped seam', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 320,
          height: 72,
          child: AdaptiveChatComposerBackdrop(fadeExtent: 20),
        ),
      ),
    );

    expect(
      find.ancestor(
        of: find.byType(BackdropFilter),
        matching: find.byType(Positioned),
      ),
      findsNothing,
    );
  });

  testWidgets('fades a low-opacity card color in from the top', (tester) async {
    const cardColor = Color(0xFF2468AC);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(cardColor: cardColor),
        home: const SizedBox(
          width: 320,
          height: 72,
          child: AdaptiveChatComposerBackdrop(),
        ),
      ),
    );

    final gradientBox = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .firstWhere(
          (widget) =>
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).gradient is LinearGradient,
        );
    final gradient = (gradientBox.decoration as BoxDecoration).gradient!;
    final colors = (gradient as LinearGradient).colors;

    expect(colors.first.a, 0);
    expect(colors.last.r, closeTo(cardColor.r, 0.001));
    expect(colors.last.g, closeTo(cardColor.g, 0.001));
    expect(colors.last.b, closeTo(cardColor.b, 0.001));
    expect(colors.last.a, lessThan(0.4));
  });
}
