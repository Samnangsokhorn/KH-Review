import 'package:travel_project/features/app/chat/views/widgets/composer/chat_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_sender.dart';
import 'package:travel_project/features/app/chat/view_models/chat_controller.dart';
import 'package:travel_project/features/app/chat/view_models/voice_record_controller.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/chat_recording_status.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/message_compose.dart';
import 'package:travel_project/features/app/chat/views/widgets/composer/voice_chat_button.dart';
import 'package:travel_project/shared/widgets/svg/svg_widget.dart';
import 'package:travel_project/core/asset/asset_svg.dart';
import 'package:travel_project/core/constant/app_size.dart';
import 'package:travel_project/core/locale/app_translation.dart';
import 'package:travel_project/core/locale/locale_key.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';
import 'package:travel_project/core/theme/app_colors.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const primaryColor = Color(0xFF3367D6);
  const normalIconColor = Color(0xFF202124);
  const recordChannel = MethodChannel('com.llfbandit.record/messages');

  setUpAll(() async {
    await MockChatData.initialize();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, (_) async => null);
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, null);
  });

  setUp(() {
    Get.testMode = true;
    Get.put(ChatController());
    final voiceController = Get.put(VoiceRecordController());
    voiceController.isRecording.value = true;
    voiceController.dragOffset.value = const Offset(
      -VoiceRecordController.defaultCancelThreshold * 0.84,
      0,
    );
  });

  tearDown(Get.reset);

  testWidgets('focusing composer does not make input rebound horizontally', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController.isRecording.value = false;
    voiceController.dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final input = find.byKey(const ValueKey('compose-input'));
    final leftPositions = <double>[tester.getTopLeft(input).dx];
    final rightPositions = <double>[tester.getTopRight(input).dx];

    await tester.tap(find.byKey(const ValueKey('text-field')));
    for (var elapsed = 0; elapsed < 480; elapsed += 20) {
      await tester.pump(const Duration(milliseconds: 20));
      leftPositions.add(tester.getTopLeft(input).dx);
      rightPositions.add(tester.getTopRight(input).dx);
    }

    for (var index = 1; index < leftPositions.length; index++) {
      expect(
        leftPositions[index],
        lessThanOrEqualTo(leftPositions[index - 1] + 0.01),
        reason:
            'The input should move left without overshooting and rebounding.',
      );
    }

    for (final right in rightPositions.skip(1)) {
      expect(
        right,
        closeTo(rightPositions.first, 0.01),
        reason: 'The input right edge should remain fixed while it expands.',
      );
    }
  });

  testWidgets('starting voice recording keeps the composer focused', (
    tester,
  ) async {
    final chatController = Get.find<ChatController>();
    final voiceController = Get.find<VoiceRecordController>();
    voiceController
      ..isRecording.value = false
      ..dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return const SizedBox(
                width: 400,
                height: 220,
                child: MessageCompose(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('text-field')));
    await tester.pump();
    expect(chatController.messageFocusNode.hasFocus, isTrue);

    voiceController
      ..isTapRecording.value = true
      ..isLocked.value = true
      ..isRecording.value = true;
    await tester.pump();
    await tester.pump(chatRecordingEntranceDuration);

    expect(find.byKey(const ValueKey('recording')), findsOneWidget);
    expect(find.byKey(const ValueKey('text-field')), findsOneWidget);
    expect(chatController.messageFocusNode.hasFocus, isTrue);
  });

  testWidgets('reply stays docked while the text field grows to multiple lines', (
    tester,
  ) async {
    final chatController = Get.find<ChatController>();
    final voiceController = Get.find<VoiceRecordController>();
    voiceController
      ..isRecording.value = false
      ..dragOffset.value = Offset.zero;

    chatController.startReply(
      ChatMessage(
        id: 'multiline-reply-target',
        clientMessageId: 'multiline-reply-target',
        conversationId: 'conversation-1',
        senderId: 'other-user',
        createdAt: DateTime(2026),
        content: 'Reply target',
        attachments: const [],
        reactions: const [],
        sendingStatus: SendingStatus.delivered,
        sender: const MessageSender(
          id: 'other-user',
          username: 'other',
          displayName: 'Other user',
          avatarUrl: null,
        ),
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return const SizedBox(
                width: 400,
                height: 260,
                child: MessageCompose(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final reply = find.byKey(const ValueKey('recording-reply-preview'));
    final input = find.byKey(const ValueKey('compose-input'));
    final replyTop = tester.getTopLeft(reply).dy;
    expect(
      tester.getTopLeft(reply).dx,
      closeTo(tester.getTopLeft(input).dx - 4, 0.01),
      reason: 'The input should be slightly inset from the reply surface.',
    );
    final singleLineInputHeight = tester.getSize(input).height;
    final singleLineComposerHeight = tester
        .getSize(find.byKey(const ValueKey('recording-reply-space')))
        .height;

    chatController.messageTextController.text = 'First\nSecond\nThird';
    await tester.pumpAndSettle();

    expect(tester.getSize(input).height, greaterThan(singleLineInputHeight));
    expect(
      tester
          .getSize(find.byKey(const ValueKey('recording-reply-space')))
          .height,
      greaterThan(singleLineComposerHeight),
    );
    expect(
      tester.getTopLeft(reply).dy,
      closeTo(replyTop, 0.01),
      reason: 'The growing input must not push or overlap the reply header.',
    );

    chatController.messageTextController.text = 'Back to one line';
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 55));

    expect(
      tester.getSize(find.byKey(const ValueKey('compose-input-background'))),
      tester.getSize(input),
      reason:
          'The blur must fill the animated height while the final newline is removed.',
    );
  });

  testWidgets('recording expands while compose actions disappear first', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController.isRecording.value = false;
    voiceController.dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    double widthFactor() => tester
        .widget<Align>(find.byKey(const ValueKey('compose-actions-width')))
        .widthFactor!;
    double actionScale(String key) => tester
        .widget<Transform>(find.byKey(ValueKey(key)))
        .transform
        .storage[0];
    double recordingLeft() => tester
        .getRect(find.byKey(const ValueKey('recording-foreground-layer')))
        .left;

    voiceController.isRecording.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(widthFactor(), 1);
    expect(actionScale('compose-location-action-scale'), 1);
    expect(actionScale('compose-attachment-action-scale'), 1);
    expect(
      tester
          .widget<AnimatedOpacity>(
            find.byKey(const ValueKey('recording-cancel-entrance-opacity')),
          )
          .opacity,
      0,
    );
    expect(
      tester
          .widget<Align>(
            find.byKey(const ValueKey('recording-cancel-entrance-width')),
          )
          .widthFactor,
      1,
    );
    expect(find.text(LocaleKeys.chatCancel.tr), findsNothing);
    var previousRecordingLeft = recordingLeft();
    final initialLocationCenter = tester.getCenter(
      find.byKey(const ValueKey('compose-location-action-scale')),
    );
    final initialAttachmentCenter = tester.getCenter(
      find.byKey(const ValueKey('compose-attachment-action-scale')),
    );

    await tester.pump(const Duration(milliseconds: 70));

    final locationScaleNearStatus = actionScale(
      'compose-location-action-scale',
    );
    final attachmentScaleNearStatus = actionScale(
      'compose-attachment-action-scale',
    );
    expect(locationScaleNearStatus, greaterThan(0));
    expect(locationScaleNearStatus, lessThan(1));
    expect(attachmentScaleNearStatus, greaterThan(0));
    expect(attachmentScaleNearStatus, lessThan(1));
    expect(locationScaleNearStatus, lessThan(widthFactor()));
    expect(
      tester.getCenter(
        find.byKey(const ValueKey('compose-location-action-scale')),
      ),
      initialLocationCenter,
    );
    expect(
      tester.getCenter(
        find.byKey(const ValueKey('compose-attachment-action-scale')),
      ),
      initialAttachmentCenter,
    );

    await tester.pump(const Duration(milliseconds: 30));

    expect(widthFactor(), lessThan(0.9));
    expect(widthFactor(), greaterThan(0));
    expect(recordingLeft(), lessThan(previousRecordingLeft));
    previousRecordingLeft = recordingLeft();

    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 44));
      final currentRecordingLeft = recordingLeft();
      expect(currentRecordingLeft, lessThan(previousRecordingLeft));
      previousRecordingLeft = currentRecordingLeft;
    }

    expect(actionScale('compose-location-action-scale'), closeTo(0, 0.001));
    expect(actionScale('compose-attachment-action-scale'), closeTo(0, 0.001));

    expect(
      tester
          .widget<AnimatedOpacity>(
            find.byKey(const ValueKey('recording-cancel-entrance-opacity')),
          )
          .opacity,
      1,
    );

    expect(find.text(LocaleKeys.chatCancel.tr), findsOneWidget);
  });

  testWidgets('active reply remains visible while recording voice', (
    tester,
  ) async {
    final chatController = Get.find<ChatController>();
    final voiceController = Get.find<VoiceRecordController>();
    voiceController
      ..isRecording.value = false
      ..dragOffset.value = Offset.zero;
    chatController.startReply(
      ChatMessage(
        id: 'reply-target',
        clientMessageId: 'reply-target',
        conversationId: 'conversation-1',
        senderId: 'friend-id',
        createdAt: DateTime(2026, 9, 2),
        content: 'Voice reply target',
        attachments: const [],
        reactions: const [],
        sendingStatus: SendingStatus.delivered,
        sender: const MessageSender(
          id: 'friend-id',
          username: 'friend',
          displayName: 'Friend',
        ),
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(
          primaryColor: primaryColor,
          cardColor: const Color(0xFFF1F3F4),
          textTheme: const TextTheme(
            displayMedium: TextStyle(color: normalIconColor),
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('recording-reply-preview')),
      findsOneWidget,
      reason: 'Normal compose and recording should share one reply surface.',
    );

    voiceController.isRecording.value = true;
    await tester.pump();

    expect(
      find.byKey(const ValueKey('recording-reply-preview')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('recording-reply-preview')),
        matching: find.text('Voice reply target'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('recording-foreground-layer')),
      findsOneWidget,
    );
    final controlsCenter = tester.getCenter(
      find.byKey(const ValueKey('composer-controls-stack')),
    );
    final initialPreviewCenter = tester.getCenter(
      find.byKey(const ValueKey('recording-reply-preview')),
    );
    final initialPreviewRect = tester.getRect(
      find.byKey(const ValueKey('recording-reply-preview')),
    );
    final initialRecordingRect = tester.getRect(
      find.byKey(const ValueKey('recording-foreground-layer')),
    );
    expect(initialPreviewCenter.dx, closeTo(controlsCenter.dx, 0.01));
    expect(
      initialPreviewRect.bottom,
      greaterThan(initialRecordingRect.top),
      reason: 'The reply surface should extend behind the recording pill.',
    );

    final recordingBottom = initialRecordingRect.bottom;
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 30));
      expect(
        tester
            .getRect(find.byKey(const ValueKey('recording-foreground-layer')))
            .bottom,
        closeTo(recordingBottom, 0.01),
        reason: 'The recording bar should expand left without moving down.',
      );
    }

    await tester.pump(const Duration(milliseconds: 120));

    final settledPreviewCenter = tester.getCenter(
      find.byKey(const ValueKey('recording-reply-preview')),
    );
    expect(settledPreviewCenter.dx, closeTo(controlsCenter.dx, 0.01));
    expect(settledPreviewCenter.dx, closeTo(initialPreviewCenter.dx, 0.01));

    final settledRecordingBottom = tester
        .getRect(find.byKey(const ValueKey('recording-foreground-layer')))
        .bottom;
    voiceController
      ..isReleasing.value = true
      ..isRecording.value = false;
    await tester.pump();
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(VoiceRecordController.releaseTransitionDuration ~/ 4);
      expect(
        tester
            .getRect(find.byKey(const ValueKey('recording-foreground-layer')))
            .bottom,
        closeTo(settledRecordingBottom, 0.01),
        reason: 'The replied recording should not move vertically on exit.',
      );
      expect(
        find.byKey(const ValueKey('recording-reply-preview')),
        findsOneWidget,
      );
    }

    voiceController.isReleasing.value = false;
    await tester.pump();
    expect(chatController.replyingTo.value, isNotNull);

    await tester.pump(const Duration(milliseconds: 180));
    voiceController
      ..isRecording.value = true
      ..isTapRecording.value = true
      ..isLocked.value = true;
    await tester.pump(chatRecordingEntranceDuration);
    final beforeDeletePreview = tester.getRect(
      find.byKey(const ValueKey('recording-reply-preview')),
    );
    final persistentReplyElement = tester.element(
      find.byKey(const ValueKey('recording-reply-preview')),
    );
    final tappedRecordingBody = tester.getRect(
      find.byKey(const ValueKey('recording-foreground-layer')),
    );
    final tappedSendButton = tester.getRect(
      find.byKey(const ValueKey('solid-recording-action')),
    );
    expect(
      tappedRecordingBody.right,
      lessThan(tappedSendButton.left),
      reason:
          'Tap recording body $tappedRecordingBody should remain separate from the send button $tappedSendButton.',
    );

    voiceController
      ..isRecording.value = false
      ..isDeleteImpact.value = true
      ..isDeleteSettling.value = true;
    await tester.pump();
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(VoiceRecordController.deleteImpactDuration ~/ 4);
      final deletingPreview = tester.getRect(
        find.byKey(const ValueKey('recording-reply-preview')),
      );
      expect(
        deletingPreview.left,
        closeTo(beforeDeletePreview.left, 0.01),
        reason: 'Tap-delete should not move the reply preview left.',
      );
      expect(
        deletingPreview.width,
        closeTo(beforeDeletePreview.width, 0.01),
        reason: 'Tap-delete should not expand the reply preview.',
      );
    }

    voiceController
      ..isDeleteImpact.value = false
      ..isDeleteSettling.value = false;
    await tester.pump();
    expect(chatController.replyingTo.value, isNotNull);
    expect(
      find.byKey(const ValueKey('recording-reply-preview')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 180));

    voiceController
      ..isRecording.value = true
      ..isTapRecording.value = false
      ..isLocked.value = false;
    await tester.pump(chatRecordingEntranceDuration);
    voiceController
      ..isRecording.value = false
      ..isDeleteImpact.value = true
      ..isDeleteSettling.value = true;
    await tester.pump(VoiceRecordController.deleteImpactDuration);
    voiceController.isDeleteImpact.value = false;
    await tester.pump(VoiceRecordController.deleteCleanupDuration);
    voiceController.isDeleteSettling.value = false;
    await tester.pump();

    expect(
      find.byKey(const ValueKey('recording-reply-preview')),
      findsOneWidget,
      reason: 'The hold-delete reply should cover the composer fade-in.',
    );
    await tester.pump(const Duration(milliseconds: 90));
    expect(
      find.byKey(const ValueKey('recording-reply-preview')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 90));
    await tester.pump(const Duration(milliseconds: 180));
    expect(
      tester.element(find.byKey(const ValueKey('recording-reply-preview'))),
      same(persistentReplyElement),
      reason: 'Deleting must not replace the existing reply surface.',
    );

    voiceController.isRecording.value = true;
    await tester.pump(chatRecordingEntranceDuration);
    expect(find.byKey(const ValueKey('composer-backdrop')), findsOneWidget);
    final expandedReplyHeight = tester
        .getSize(find.byKey(const ValueKey('recording-reply-space')))
        .height;

    voiceController
      ..isReleasing.value = true
      ..isRecording.value = false;
    await tester.pump(VoiceRecordController.releaseTransitionDuration);
    voiceController.isReleasing.value = false;
    chatController.cancelReply();
    await tester.pump();

    expect(chatController.replyingTo.value, isNull);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('recording-reply-space')))
          .height,
      closeTo(expandedReplyHeight, 0.01),
    );
    await tester.pump(const Duration(milliseconds: 90));
    final shrinkingReplyHeight = tester
        .getSize(find.byKey(const ValueKey('recording-reply-space')))
        .height;
    expect(shrinkingReplyHeight, lessThan(expandedReplyHeight));
    expect(
      shrinkingReplyHeight,
      greaterThan(ChatLayout.compactComposerControlSize),
    );
    await tester.pump(const Duration(milliseconds: 90));
    expect(
      tester
          .getSize(find.byKey(const ValueKey('recording-reply-space')))
          .height,
      closeTo(ChatLayout.compactComposerControlSize, 0.01),
    );
    expect(
      find.byKey(const ValueKey('recording-reply-preview')),
      findsOneWidget,
      reason: 'The old reply should cover the full composer return.',
    );
    await tester.pump(const Duration(milliseconds: 180));
    expect(find.byKey(const ValueKey('recording-reply-preview')), findsNothing);
    expect(
      find.byKey(const ValueKey('recording-foreground-layer')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('compose-input')), findsOneWidget);
  });

  testWidgets('tap recording never shows the hold-to-cancel label', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController
      ..isRecording.value = true
      ..isTapRecording.value = true
      ..isLocked.value = true
      ..dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.pump(chatRecordingEntranceDuration);

    expect(find.text(LocaleKeys.chatCancel.tr), findsNothing);
    expect(
      find.byKey(const ValueKey('recording-cancel-entrance-opacity')),
      findsNothing,
    );

    final backingRect = tester.getRect(
      find.byKey(const ValueKey('recording-backing-layer')),
    );
    final blueForegroundRect = tester.getRect(
      find.byKey(const ValueKey('recording-foreground-layer')),
    );
    final initialBackingColor =
        (tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byKey(
                          const ValueKey('recording-backing-layer'),
                        ),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration)
            .color;
    expect(blueForegroundRect.right, closeTo(backingRect.right - 2, 0.01));
    expect(blueForegroundRect.width, lessThan(300));

    voiceController.isDeleting.value = true;
    await tester.pump(VoiceRecordController.deleteTravelDuration);

    final backingDecoration =
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: find.byKey(const ValueKey('recording-backing-layer')),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;
    expect(backingDecoration.color, initialBackingColor);
  });

  testWidgets('hold microphone follows drag while its touch target stays put', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController.dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Center(child: VoiceChatButton(controller: voiceController)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    Offset visualOffset(String key) {
      final transform = tester.widget<Transform>(find.byKey(ValueKey(key)));
      return Offset(
        transform.transform.storage[12],
        transform.transform.storage[13],
      );
    }

    expect(visualOffset('recording-mic-drag-translation'), Offset.zero);

    voiceController.dragOffset.value = const Offset(-80, -40);
    await tester.pump();

    expect(
      visualOffset('recording-mic-drag-translation'),
      const Offset(-9.6, -6),
    );
    expect(visualOffset('recording-mic-breath'), const Offset(-9.6, -6));

    voiceController.isLocked.value = true;
    await tester.pump();

    expect(
      visualOffset('recording-mic-drag-translation'),
      const Offset(-9.6, -6),
    );

    await tester.pump(const Duration(milliseconds: 90));
    final halfwayToLock = visualOffset('recording-mic-drag-translation');
    expect(halfwayToLock.dx, greaterThan(-9.6));
    expect(halfwayToLock.dx, lessThan(0));
    expect(halfwayToLock.dy, greaterThan(-6));
    expect(halfwayToLock.dy, lessThan(0));

    await tester.pump(const Duration(milliseconds: 90));
    expect(visualOffset('recording-mic-drag-translation'), Offset.zero);
  });

  testWidgets(
    'near delete uses stacked recording backgrounds and turns only the bin icon red',
    (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslation(),
          locale: AppTranslation.localeENG,
          theme: ThemeData(
            primaryColor: primaryColor,
            cardColor: const Color(0xFFF1F3F4),
            textTheme: const TextTheme(
              displayMedium: TextStyle(color: normalIconColor),
            ),
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                AppSize.init(context);
                return MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(0.8)),
                  child: const SizedBox(
                    width: 400,
                    height: 220,
                    child: MessageCompose(),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 220));

      final backing = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byKey(const ValueKey('recording-backing-layer')),
          matching: find.byType(DecoratedBox),
        ),
      );
      final backingDecoration = backing.decoration as BoxDecoration;
      expect(backingDecoration.color, const Color(0xFFF1F3F4));
      expect(
        (backingDecoration.borderRadius! as BorderRadius).topLeft.x,
        greaterThan(0),
      );

      final foreground = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byKey(const ValueKey('recording-foreground-layer')),
          matching: find.byType(DecoratedBox),
        ),
      );
      final foregroundDecoration = foreground.decoration as BoxDecoration;
      expect(foregroundDecoration.color, primaryColor);
      expect(foregroundDecoration.border, isNull);
      expect(
        (foregroundDecoration.borderRadius! as BorderRadius).topLeft.x,
        greaterThan(0),
      );

      final deleteTarget = find.byKey(
        const ValueKey('recording-delete-target'),
      );
      final binPaints = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: deleteTarget,
              matching: find.byType(CustomPaint),
            ),
          )
          .where(
            (paint) =>
                paint.painter?.runtimeType.toString() ==
                '_DeleteBinBackgroundPainter',
          )
          .toList();
      expect(binPaints, hasLength(1));
      final dynamic binPainter = binPaints.single.painter;
      expect(binPainter.backgroundColor, const Color(0xFFF1F3F4));

      final binShadowDecoration = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: deleteTarget,
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .singleWhere((decoration) => decoration.boxShadow != null);
      expect(binShadowDecoration.boxShadow!.single.color.a, 0);

      final binIcons = tester
          .widgetList<SvgWidget>(
            find.descendant(of: deleteTarget, matching: find.byType(SvgWidget)),
          )
          .where((icon) => icon.svg == AssetSVG.chatVoiceDelete)
          .toList();
      expect(binIcons, hasLength(2));
      expect(binIcons.every((icon) => icon.color == AppColors.red), isTrue);

      await tester.pump(const Duration(milliseconds: 100));

      final enteredBacking = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byKey(const ValueKey('recording-backing-layer')),
          matching: find.byType(DecoratedBox),
        ),
      );
      final enteredBackingDecoration =
          enteredBacking.decoration as BoxDecoration;
      expect(
        (enteredBackingDecoration.borderRadius! as BorderRadius).topLeft.x,
        closeTo(20, 0.001),
      );

      final enteredForeground = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byKey(const ValueKey('recording-foreground-layer')),
          matching: find.byType(DecoratedBox),
        ),
      );
      final enteredForegroundDecoration =
          enteredForeground.decoration as BoxDecoration;
      expect(
        (enteredForegroundDecoration.borderRadius! as BorderRadius).topLeft.x,
        closeTo(18, 0.001),
      );
    },
  );

  testWidgets('backing connects before the blue recording layer follows', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController.dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(
          primaryColor: primaryColor,
          cardColor: const Color(0xFFF1F3F4),
          textTheme: const TextTheme(
            displayMedium: TextStyle(color: normalIconColor),
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));

    Positioned backing() => tester.widget<Positioned>(
      find.byKey(const ValueKey('recording-backing-layer')),
    );
    Positioned foreground() => tester.widget<Positioned>(
      find.byKey(const ValueKey('recording-foreground-layer')),
    );
    double backingRadius() {
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byKey(const ValueKey('recording-backing-layer')),
          matching: find.byType(DecoratedBox),
        ),
      );
      final decoration = box.decoration as BoxDecoration;
      return (decoration.borderRadius! as BorderRadius).topLeft.x;
    }

    double foregroundRadius() {
      final foregroundBackground = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byKey(const ValueKey('recording-foreground-layer')),
          matching: find.byType(DecoratedBox),
        ),
      );
      final decoration = foregroundBackground.decoration as BoxDecoration;
      return (decoration.borderRadius! as BorderRadius).topLeft.x;
    }

    Color binBackgroundColor() {
      final deleteTarget = find.byKey(
        const ValueKey('recording-delete-target'),
      );
      final paint = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: deleteTarget,
              matching: find.byType(CustomPaint),
            ),
          )
          .singleWhere(
            (paint) =>
                paint.painter?.runtimeType.toString() ==
                '_DeleteBinBackgroundPainter',
          );
      final dynamic painter = paint.painter;
      return painter.backgroundColor as Color;
    }

    final restingBackingLeft = backing().left!;
    final restingForegroundLeft = foreground().left!;
    expect(binBackgroundColor(), isNot(const Color(0xFFF1F3F4)));

    voiceController.dragOffset.value = const Offset(
      -VoiceRecordController.defaultCancelThreshold * 0.84,
      0,
    );
    await tester.pump();

    expect(binBackgroundColor(), isNot(const Color(0xFFF1F3F4)));
    expect(backingRadius(), closeTo(20, 0.001));
    expect(foregroundRadius(), closeTo(18, 0.001));

    await tester.pump(const Duration(milliseconds: 80));

    expect(binBackgroundColor(), const Color(0xFFF1F3F4));
    expect(backingRadius(), closeTo(20, 0.001));
    expect(foregroundRadius(), closeTo(18, 0.001));
    expect(backing().left, closeTo(2, 0.001));
    expect(foreground().left, closeTo(4, 0.001));

    voiceController.dragOffset.value = Offset.zero;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    voiceController.dragOffset.value = const Offset(
      -VoiceRecordController.defaultCancelThreshold * 0.18,
      0,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    final connectedBinBackground = binBackgroundColor();
    expect(connectedBinBackground.a, closeTo(1, 0.001));
    expect(connectedBinBackground.r, closeTo(241 / 255, 0.001));
    expect(connectedBinBackground.g, closeTo(243 / 255, 0.001));
    expect(connectedBinBackground.b, closeTo(244 / 255, 0.001));
    expect(backing().left, closeTo(restingBackingLeft, 0.001));

    voiceController.dragOffset.value = const Offset(
      -VoiceRecordController.defaultCancelThreshold * 0.30,
      0,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    final connectedBackingLeft = backing().left!;
    expect(connectedBackingLeft, lessThan(restingBackingLeft));
    expect(foreground().left, closeTo(restingForegroundLeft, 0.001));
    expect(backingRadius(), closeTo(20, 0.001));

    voiceController.dragOffset.value = const Offset(
      -VoiceRecordController.defaultCancelThreshold * 0.36,
      0,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(backing().left, closeTo(connectedBackingLeft, 0.001));
    expect(foreground().left, lessThan(restingForegroundLeft));
    expect(backingRadius(), closeTo(20, 0.001));
    expect(foregroundRadius(), closeTo(18, 0.01));

    voiceController.dragOffset.value = const Offset(
      -VoiceRecordController.defaultCancelThreshold * 0.46,
      0,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    final connectedForegroundLeft = foreground().left!;
    expect(connectedForegroundLeft, lessThan(restingForegroundLeft));
    expect(foregroundRadius(), closeTo(18, 0.01));

    voiceController.dragOffset.value = const Offset(
      -VoiceRecordController.defaultCancelThreshold * 0.50,
      0,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(foreground().left, closeTo(connectedForegroundLeft, 0.001));
    expect(foregroundRadius(), closeTo(18, 0.001));

    voiceController.dragOffset.value = const Offset(
      -VoiceRecordController.defaultCancelThreshold * 0.24,
      0,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(foreground().left, closeTo(restingForegroundLeft, 0.001));
    expect(backing().left, greaterThan(connectedBackingLeft));
    expect(backing().left, lessThan(restingBackingLeft));
    expect(backingRadius(), closeTo(20, 0.001));
    expect(foregroundRadius(), closeTo(18, 0.001));
  });

  testWidgets('compose actions wait for the delete target to fade out', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(
          primaryColor: primaryColor,
          cardColor: const Color(0xFFF1F3F4),
          textTheme: const TextTheme(
            displayMedium: TextStyle(color: normalIconColor),
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 220));

    voiceController.isRecording.value = false;
    voiceController.dragOffset.value = Offset.zero;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final composeActionsFade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('expanded-compose-actions')),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    final deleteTargetFade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('recording-delete-target')),
            matching: find.byType(FadeTransition),
          )
          .first,
    );

    expect(deleteTargetFade.opacity.value, greaterThan(0));
    expect(composeActionsFade.opacity.value, 0);

    await tester.pump(const Duration(milliseconds: 100));

    expect(composeActionsFade.opacity.value, greaterThan(0));
    expect(find.byKey(const ValueKey('recording-delete-target')), findsNothing);
  });

  testWidgets('composer returns while the delete bin fades', (tester) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController.isTapRecording.value = true;
    voiceController.isLocked.value = true;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(
          primaryColor: primaryColor,
          cardColor: const Color(0xFFF1F3F4),
          textTheme: const TextTheme(
            displayMedium: TextStyle(color: normalIconColor),
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(chatRecordingEntranceDuration);

    double composeActionsWidthFactor() {
      return tester
          .widget<Align>(find.byKey(const ValueKey('compose-actions-width')))
          .widthFactor!;
    }

    expect(composeActionsWidthFactor(), 0);

    voiceController.isDeleteImpact.value = true;
    voiceController.isRecording.value = false;
    voiceController.isDeleteSettling.value = true;
    voiceController.isDeleting.value = false;
    await tester.pump();

    var previousBinOpacity = 1.0;
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(const Duration(milliseconds: 40));
      final currentBinOpacity = tester
          .widget<Opacity>(
            find.byKey(const ValueKey('recording-delete-impact-opacity')),
          )
          .opacity;
      expect(currentBinOpacity, lessThanOrEqualTo(previousBinOpacity));
      previousBinOpacity = currentBinOpacity;
    }

    expect(find.byKey(const ValueKey('recording')), findsNothing);
    expect(find.byKey(const ValueKey('compose-input')), findsOneWidget);
    expect(find.byKey(const ValueKey('solid-recording-action')), findsNothing);
    expect(composeActionsWidthFactor(), greaterThan(0));
    expect(composeActionsWidthFactor(), lessThan(1));
    final returningMicX = tester
        .getCenter(find.byKey(const ValueKey('idle-recording-action')))
        .dx;
    final fadingBin = tester.widget<Opacity>(
      find.byKey(const ValueKey('recording-delete-impact-opacity')),
    );
    expect(fadingBin.opacity, greaterThan(0));
    expect(fadingBin.opacity, lessThan(1));

    await tester.pump(
      VoiceRecordController.deleteImpactDuration -
          (VoiceRecordController.deleteComposerReturnDuration ~/ 2),
    );
    expect(composeActionsWidthFactor(), 1);
    expect(
      tester.getCenter(find.byKey(const ValueKey('idle-recording-action'))).dx,
      lessThan(returningMicX),
    );
    expect(
      tester
          .widget<Opacity>(
            find.byKey(const ValueKey('recording-delete-impact-opacity')),
          )
          .opacity,
      0,
    );

    voiceController.isDeleteImpact.value = false;
    await tester.pump();
    expect(
      tester
          .widget<Opacity>(
            find.byKey(const ValueKey('recording-delete-impact-opacity')),
          )
          .opacity,
      0,
    );

    voiceController.isDeleteSettling.value = false;
    voiceController.isLocked.value = false;
    voiceController.isTapRecording.value = false;
    await tester.pump();
    expect(composeActionsWidthFactor(), 1);
  });

  testWidgets('locked hold delete does not restore recording before composer', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController
      ..isTapRecording.value = false
      ..isLocked.value = true
      ..dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(primaryColor: primaryColor),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return const SizedBox(
                width: 400,
                height: 220,
                child: MessageCompose(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(chatRecordingEntranceDuration);
    expect(find.byKey(const ValueKey('recording')), findsOneWidget);

    voiceController
      ..isDeleteImpact.value = true
      ..isRecording.value = false
      ..isDeleteSettling.value = true
      ..isDeleting.value = false;
    await tester.pump();

    expect(find.byKey(const ValueKey('recording')), findsNothing);
    expect(find.byKey(const ValueKey('compose-input')), findsOneWidget);

    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.byKey(const ValueKey('recording')), findsNothing);
      expect(find.byKey(const ValueKey('compose-input')), findsOneWidget);
    }
  });

  testWidgets('delete travels left then shrinks status from both sides', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController.dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(
          primaryColor: primaryColor,
          cardColor: const Color(0xFFF1F3F4),
          textTheme: const TextTheme(
            displayMedium: TextStyle(color: normalIconColor),
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    double backingRadius() {
      final backing = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byKey(const ValueKey('recording-backing-layer')),
          matching: find.byType(DecoratedBox),
        ),
      );
      final decoration = backing.decoration as BoxDecoration;
      return (decoration.borderRadius! as BorderRadius).topLeft.x;
    }

    Color binBackgroundColor() {
      final paint = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byKey(const ValueKey('recording-delete-target')),
              matching: find.byType(CustomPaint),
            ),
          )
          .singleWhere(
            (paint) =>
                paint.painter?.runtimeType.toString() ==
                '_DeleteBinBackgroundPainter',
          );
      final dynamic painter = paint.painter;
      return painter.backgroundColor as Color;
    }

    final cancel = find.text(LocaleKeys.chatCancel.tr);
    expect(cancel, findsOneWidget);
    final restingX = tester.getTopLeft(cancel).dx;
    final statusBeforePreparation = tester.getRect(
      find.byKey(const ValueKey('recording-backing-layer')),
    );
    final durationCenterX = tester
        .getCenter(find.byKey(const ValueKey('recording-duration')))
        .dx;
    double travelOpacity() => tester
        .widget<Opacity>(
          find.byKey(const ValueKey('recording-delete-travel-opacity')),
        )
        .opacity;

    expect(binBackgroundColor(), isNot(const Color(0xFFF1F3F4)));
    expect(backingRadius(), closeTo(20, 0.001));
    voiceController.isDeletePreparing.value = true;
    await tester.pump();
    await tester.pump(VoiceRecordController.deletePreparationDuration);

    expect(binBackgroundColor(), const Color(0xFFF1F3F4));
    expect(
      tester.getRect(find.byKey(const ValueKey('recording-backing-layer'))),
      statusBeforePreparation,
    );
    expect(backingRadius(), closeTo(20, 0.001));

    voiceController.isDeletePreparing.value = false;
    voiceController.isDeleting.value = true;
    await tester.pump();
    expect(tester.getTopLeft(cancel).dx, closeTo(restingX, 2));
    expect(travelOpacity(), 1);

    await tester.pump(VoiceRecordController.deleteTravelDuration ~/ 2);
    final halfwayX = tester.getTopLeft(cancel).dx;
    expect(halfwayX, lessThan(restingX - 20));
    expect(binBackgroundColor(), const Color(0xFFF1F3F4));
    expect(travelOpacity(), greaterThan(0));
    expect(travelOpacity(), lessThan(1));

    await tester.pump(VoiceRecordController.deleteTravelDuration ~/ 2);

    expect(tester.getTopLeft(cancel).dx, lessThan(halfwayX - 20));
    expect(binBackgroundColor(), const Color(0xFFF1F3F4));
    expect(travelOpacity(), 0);

    final statusBeforeImpact = tester.getRect(
      find.byKey(const ValueKey('recording-backing-layer')),
    );
    expect(backingRadius(), closeTo(20, 0.001));
    voiceController.isDeleteImpact.value = true;
    voiceController.isRecording.value = false;
    voiceController.isDeleteSettling.value = true;
    await tester.pump();
    await tester.pump(VoiceRecordController.releaseTransitionDuration ~/ 2);

    expect(travelOpacity(), 0);
    final shrinkingStatus = tester.getRect(
      find.byKey(const ValueKey('recording-backing-layer')),
    );
    expect(shrinkingStatus.left, greaterThan(statusBeforeImpact.left));
    expect(shrinkingStatus.right, lessThan(statusBeforeImpact.right));
    expect(backingRadius(), closeTo(20, 0.001));
    expect(
      tester.getCenter(find.byKey(const ValueKey('recording-duration'))).dx,
      closeTo(durationCenterX, 0.01),
    );
    expect(
      tester
          .widget<AnimatedOpacity>(
            find.byKey(const ValueKey('recording-duration-opacity')),
          )
          .opacity,
      0,
    );

    await tester.pump(VoiceRecordController.releaseTransitionDuration ~/ 2);
    final releasedStatusLeft = tester
        .getRect(find.byKey(const ValueKey('recording-backing-layer')))
        .left;
    voiceController.isDeleteImpact.value = false;
    voiceController.isDeleting.value = false;
    await tester.pump();

    final composeInputLeft = tester
        .getRect(find.byKey(const ValueKey('compose-input')))
        .left;
    expect(releasedStatusLeft, closeTo(composeInputLeft, 0.01));
  });

  testWidgets('cancel follows the bubble left while merging before release', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController.dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(
          primaryColor: primaryColor,
          cardColor: const Color(0xFFF1F3F4),
          textTheme: const TextTheme(
            displayMedium: TextStyle(color: normalIconColor),
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(chatRecordingEntranceDuration);

    final cancel = find.text(LocaleKeys.chatCancel.tr);
    expect(cancel, findsOneWidget);
    final restingX = tester.getTopLeft(cancel).dx;

    voiceController.dragOffset.value = const Offset(
      -VoiceRecordController.defaultCancelThreshold * 0.80,
      0,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    expect(tester.getTopLeft(cancel).dx, lessThan(restingX - 20));
  });

  testWidgets('cancel remains visible halfway through the lock transition', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController.dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(
          primaryColor: primaryColor,
          cardColor: const Color(0xFFF1F3F4),
          textTheme: const TextTheme(
            displayMedium: TextStyle(color: normalIconColor),
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(chatRecordingEntranceDuration);

    expect(find.text(LocaleKeys.chatCancel.tr), findsOneWidget);

    voiceController.isLocked.value = true;
    voiceController.dragOffset.value = Offset.zero;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));

    expect(find.text(LocaleKeys.chatCancel.tr), findsOneWidget);
  });

  testWidgets(
    'send button scale is between hold and locked sizes mid-transition',
    (tester) async {
      final voiceController = Get.find<VoiceRecordController>();
      voiceController.dragOffset.value = Offset.zero;

      await tester.pumpWidget(
        GetMaterialApp(
          translations: AppTranslation(),
          locale: AppTranslation.localeENG,
          theme: ThemeData(
            primaryColor: primaryColor,
            cardColor: const Color(0xFFF1F3F4),
            textTheme: const TextTheme(
              displayMedium: TextStyle(color: normalIconColor),
            ),
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                AppSize.init(context);
                return MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(0.8)),
                  child: const SizedBox(
                    width: 400,
                    height: 220,
                    child: MessageCompose(),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 220));

      voiceController.isLocked.value = true;
      voiceController.dragOffset.value = Offset.zero;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));

      final sendIcon = find.byWidgetPredicate(
        (widget) => widget is SvgWidget && widget.svg == AssetSVG.chatSend,
      );
      expect(sendIcon, findsOneWidget);

      final renderBox = tester.renderObject<RenderBox>(sendIcon);
      final visualScale = renderBox.getTransformTo(null).getMaxScaleOnAxis();
      expect(visualScale, greaterThan(1.05));
      expect(visualScale, lessThan(1.7));
    },
  );

  testWidgets('recording status shrinks from both sides on release', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController.dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(
          primaryColor: primaryColor,
          cardColor: const Color(0xFFF1F3F4),
          textTheme: const TextTheme(
            displayMedium: TextStyle(color: normalIconColor),
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    final solidAction = find.byKey(const ValueKey('solid-recording-action'));
    final recordingMic = find.descendant(
      of: solidAction,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is SvgWidget && widget.svg == AssetSVG.chatOutlineVoice,
      ),
    );
    final expandedScale = tester
        .renderObject<RenderBox>(recordingMic)
        .getTransformTo(null)
        .getMaxScaleOnAxis();
    expect(
      tester
          .getRect(find.byKey(const ValueKey('recording-foreground-layer')))
          .right,
      closeTo(tester.getCenter(solidAction).dx, 0.01),
    );
    final statusRectBeforeRelease = tester.getRect(
      find.byKey(const ValueKey('recording-foreground-layer')),
    );

    voiceController.isReleasing.value = true;
    voiceController.isRecording.value = false;
    await tester.pump();
    await tester.pump(VoiceRecordController.releaseTransitionDuration ~/ 2);

    final shrinkingScale = tester
        .renderObject<RenderBox>(recordingMic)
        .getTransformTo(null)
        .getMaxScaleOnAxis();
    expect(shrinkingScale, greaterThan(1));
    expect(shrinkingScale, lessThan(expandedScale));
    final shrinkingStatusRect = tester.getRect(
      find.byKey(const ValueKey('recording-foreground-layer')),
    );
    expect(shrinkingStatusRect.left, greaterThan(statusRectBeforeRelease.left));
    expect(shrinkingStatusRect.right, lessThan(statusRectBeforeRelease.right));

    await tester.pump(VoiceRecordController.releaseTransitionDuration ~/ 2);
    final releasedStatusLeft = tester
        .getRect(find.byKey(const ValueKey('recording-backing-layer')))
        .left;
    voiceController.isReleasing.value = false;
    await tester.pump();
    final composeInputLeft = tester
        .getRect(find.byKey(const ValueKey('compose-input')))
        .left;
    expect(releasedStatusLeft, closeTo(composeInputLeft, 0.01));
    expect(find.byKey(const ValueKey('solid-recording-action')), findsNothing);
  });

  testWidgets('microphone sound pulse disappears when recording ends', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController.dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(
          primaryColor: primaryColor,
          cardColor: const Color(0xFFF1F3F4),
          textTheme: const TextTheme(
            displayMedium: TextStyle(color: normalIconColor),
          ),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.8)),
                child: const SizedBox(
                  width: 400,
                  height: 220,
                  child: MessageCompose(),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 220));

    voiceController.isRecording.value = false;
    await tester.pump();
    expect(find.byKey(const ValueKey('recording-mic-breath')), findsNothing);
  });

  testWidgets('locked hold-record send stays anchored and shrinks on delete', (
    tester,
  ) async {
    final voiceController = Get.find<VoiceRecordController>();
    voiceController
      ..isTapRecording.value = false
      ..isLocked.value = true
      ..dragOffset.value = Offset.zero;

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslation(),
        locale: AppTranslation.localeENG,
        theme: ThemeData(primaryColor: primaryColor),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              AppSize.init(context);
              return const SizedBox(
                width: 400,
                height: 220,
                child: MessageCompose(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(chatRecordingEntranceDuration);

    final action = find.byKey(const ValueKey('solid-recording-action'));
    final initialCenter = tester.getCenter(action);
    final initialScale = tester
        .widget<AnimatedScale>(
          find.byKey(const ValueKey('recording-delete-action-animation')),
        )
        .scale;

    voiceController.isDeletePreparing.value = true;
    await tester.pump();
    await tester.pump(VoiceRecordController.deletePreparationDuration);
    voiceController
      ..isDeletePreparing.value = false
      ..isDeleting.value = true;
    await tester.pump();
    await tester.pump(VoiceRecordController.deleteTravelDuration ~/ 2);

    expect(voiceController.isTapRecording.value, isFalse);
    expect(tester.getCenter(action), initialCenter);
    expect(
      tester
          .widget<AnimatedScale>(
            find.byKey(const ValueKey('recording-delete-action-animation')),
          )
          .scale,
      lessThan(initialScale),
    );
  });
}
