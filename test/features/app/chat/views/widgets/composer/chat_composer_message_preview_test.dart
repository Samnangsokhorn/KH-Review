import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_composer_message_preview.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';
import 'package:travel_project/core/locale/app_translation.dart';

void main() {
  testWidgets('does not overflow while its parent height animates', (
    tester,
  ) async {
    final message = ChatMessage(
      id: 'reply-target',
      clientMessageId: 'reply-target',
      conversationId: 'conversation-1',
      senderId: 'current-user',
      createdAt: DateTime(2026),
      content: 'Yes, the Today separator should appear above your message.',
      attachments: const [],
      reactions: const [],
      sendingStatus: SendingStatus.delivered,
    );

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              height: 5,
              child: ChatComposerMessagePreview(
                message: message,
                title: 'You',
                onClose: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
