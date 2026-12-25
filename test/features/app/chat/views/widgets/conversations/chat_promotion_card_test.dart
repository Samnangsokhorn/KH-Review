import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:travel_project/features/app/chat/views/widgets/conversations/chat_promotion_card.dart';
import 'package:travel_project/core/constant/app_size.dart';

void main() {
  setUp(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });
  tearDown(() {
    VisibilityDetectorController.instance.updateInterval = const Duration(
      milliseconds: 500,
    );
  });
  testWidgets('promotion carousel updates the selected page after a swipe', (
    tester,
  ) async {
    var selectedPage = 0;
    var active = true;
    late StateSetter rebuild;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return StatefulBuilder(
                builder: (context, setState) {
                  rebuild = setState;
                  return TickerMode(
                    enabled: active,
                    child: ChatPromotionCard(
                      selectedPage: selectedPage,
                      onPageChanged: (page) {
                        setState(() => selectedPage = page);
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );

    expect(find.byType(PageView), findsOneWidget);
    expect(selectedPage, 0);

    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(selectedPage, 1);

    rebuild(() => active = false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(selectedPage, 1);
    expect(tester.binding.hasScheduledFrame, isFalse);

    rebuild(() => active = true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(selectedPage, 2);
  });
}
