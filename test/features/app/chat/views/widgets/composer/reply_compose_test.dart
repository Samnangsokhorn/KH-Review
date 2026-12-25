import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/chat_location.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/models/temp/reply_message.dart';
import 'package:travel_project/features/app/chat/views/widgets/common/chat_message_preview_text.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/reply_compose.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';
import 'package:travel_project/core/locale/app_translation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('attachment-only replies render their message type', (
    tester,
  ) async {
    Future<void> pumpReply(AttachmentKind kind) {
      return tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslation(),
          locale: AppTranslation.localeENG,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                AppSize.init(context);
                return Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 320,
                    child: ReplyComposition(
                      reply: ReplyMessage(
                        id: 'reply-target',
                        attachments: [
                          MessageAttachment(
                            id: 'attachment',
                            kind: kind,
                            originalName: 'clip.mp4',
                            waveform: const [],
                          ),
                        ],
                      ),
                      replierName: 'You',
                      isMine: true,
                      messageBubble: const SizedBox(width: 180, height: 60),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    await pumpReply(AttachmentKind.VOICE);
    expect(find.text('Voice message'), findsOneWidget);

    await pumpReply(AttachmentKind.VIDEO);
    expect(find.text('Video'), findsOneWidget);

    await pumpReply(AttachmentKind.IMAGE);
    expect(find.text('Photo'), findsOneWidget);

    await pumpReply(AttachmentKind.STICKER);
    expect(find.text('Sticker'), findsOneWidget);
  });

  test('location replies use their localized message type', () {
    final preview = chatMessagePreviewText(
      fallback: 'Message',
      locationLabel: 'Location',
      location: const ChatLocation(
        latitude: 11.5564,
        longitude: 104.9282,
        title: 'Wat Phnom',
      ),
    );

    expect(preview, 'Location');
  });
}
