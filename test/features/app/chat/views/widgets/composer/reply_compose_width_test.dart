import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/temp/reply_message.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/reply_compose.dart';
import 'package:travel_project/core/constant/app_size.dart';

void main() {
  testWidgets('reply text grows the bubble within the available width', (
    tester,
  ) async {
    const bubbleKey = ValueKey('message-body');
    Future<void> pumpPreview(String content, double availableWidth) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                AppSize.init(context);
                return Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: availableWidth,
                    child: ReplyComposition(
                      reply: ReplyMessage(
                        id: 'reply',
                        content: content,
                        attachments: const [],
                      ),
                      replierName: 'You',
                      isMine: true,
                      messageBubble: Container(
                        key: bubbleKey,
                        width: 90,
                        height: 40,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    await pumpPreview('Hi', 320);
    expect(tester.getSize(find.byKey(bubbleKey)).width, 90);

    await pumpPreview('Longer reply', 320);
    final expandedWidth = tester.getSize(find.byKey(bubbleKey)).width;
    expect(expandedWidth, greaterThan(90));
    expect(expandedWidth, lessThan(320));

    await pumpPreview('A very long quoted message ' * 30, 220);
    expect(tester.getSize(find.byKey(bubbleKey)).width, 220);
    expect(tester.takeException(), isNull);
  });
}
