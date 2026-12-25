import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_project/features/app/chat/models/chat_location.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/models/temp/message_page.dart';
import 'package:travel_project/features/app/chat/view_models/chat_controller.dart';
import 'package:travel_project/core/utils/enum/attachment_kind.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(MockChatData.initialize);

  test('selection toggles whole messages and returns chronological order', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final older = _message(
      'older',
      const [],
    ).copyWith(createdAt: DateTime(2026, 1, 1));
    final newer = _message(
      'newer',
      const [],
    ).copyWith(createdAt: DateTime(2026, 1, 2));
    controller.messagePage.value = MessagePage(
      messages: [newer, older],
      nextCursor: null,
      hasMore: false,
    );
    controller.startMessageSelection(newer);
    controller.toggleMessageSelection(older);
    expect(controller.selectedMessages.map((m) => m.clientMessageId), [
      'older',
      'newer',
    ]);
    controller.toggleMessageSelection(newer);
    expect(controller.selectedMessages.single.clientMessageId, 'older');
    controller.toggleMessageSelection(older);
    expect(controller.isSelectingMessages.value, isTrue);
    expect(controller.selectedMessages, isEmpty);
    controller.cancelMessageSelection();
    expect(controller.isSelectingMessages.value, isFalse);
  });

  test('bulk delete leaves unselected messages and clears selection', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final first = _message('first', const []);
    final second = _message('second', const []);
    final keep = _message('keep', const []);
    controller.messagePage.value = MessagePage(
      messages: [first, second, keep],
      nextCursor: null,
      hasMore: false,
    );
    controller.startMessageSelection(first);
    controller.toggleMessageSelection(second);
    controller.deleteSelectedMessages(false);
    expect(
      controller.messagePage.value.messages.single.clientMessageId,
      'keep',
    );
    expect(controller.isSelectingMessages.value, isFalse);
    expect(controller.selectedMessages, isEmpty);
  });

  test('deleted messages cannot enter selection', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    controller.startMessageSelection(
      _message('deleted', const []).copyWith(deletedAt: DateTime(2026)),
    );
    expect(controller.isSelectingMessages.value, isFalse);
  });

  test('album attachments can be selected independently', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    const first = MessageAttachment(
      id: 'photo-1',
      kind: AttachmentKind.IMAGE,
      originalName: 'first.jpg',
      contentUrl: '/tmp/first.jpg',
      waveform: [],
    );
    const second = MessageAttachment(
      id: 'photo-2',
      kind: AttachmentKind.IMAGE,
      originalName: 'second.jpg',
      contentUrl: '/tmp/second.jpg',
      waveform: [],
    );
    final album = _message('album', const [
      first,
      second,
    ]).copyWith(content: 'Trip caption');
    controller.messagePage.value = MessagePage(
      messages: [album],
      nextCursor: null,
      hasMore: false,
    );

    controller.startMessageSelection(album);
    expect(controller.isSelectingMessages.value, isTrue);
    expect(controller.selectionCount, 0);

    controller.startAttachmentSelection(album, first);
    controller.toggleAttachmentSelection(album, second);

    expect(controller.selectionCount, 2);
    expect(controller.isAttachmentSelected(album, first), isTrue);
    expect(controller.isAttachmentSelected(album, second), isTrue);
    expect(controller.selectedMessages.single.attachments, [first, second]);
    expect(controller.selectedMessages.single.content, 'Trip caption');

    controller.toggleAttachmentSelection(album, first);

    expect(controller.selectionCount, 1);
    expect(controller.selectedMessages.single.attachments, [second]);
  });

  test('partial album delete keeps unselected attachments', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    const first = MessageAttachment(
      id: 'photo-1',
      kind: AttachmentKind.IMAGE,
      originalName: 'first.jpg',
      contentUrl: '/tmp/first.jpg',
      waveform: [],
    );
    const second = MessageAttachment(
      id: 'photo-2',
      kind: AttachmentKind.IMAGE,
      originalName: 'second.jpg',
      contentUrl: '/tmp/second.jpg',
      waveform: [],
    );
    final album = _message('album', const [first, second]);
    controller.messagePage.value = MessagePage(
      messages: [album],
      nextCursor: null,
      hasMore: false,
    );
    controller.startAttachmentSelection(album, first);

    controller.deleteSelectedMessages(false);

    expect(controller.messagePage.value.messages.single.attachments, [second]);
    expect(controller.isSelectingMessages.value, isFalse);
  });

  test('deleting the last selected album attachment removes its message', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    const photo = MessageAttachment(
      id: 'photo-1',
      kind: AttachmentKind.IMAGE,
      originalName: 'photo.jpg',
      contentUrl: '/tmp/photo.jpg',
      waveform: [],
    );
    final album = _message('album', const [photo]);
    controller.messagePage.value = MessagePage(
      messages: [album],
      nextCursor: null,
      hasMore: false,
    );
    controller.startAttachmentSelection(album, photo);

    controller.deleteSelectedMessages(false);

    expect(controller.messagePage.value.messages, isEmpty);
  });

  test(
    'forwarding an album subset includes only selected attachments',
    () async {
      final controller = ChatController();
      addTearDown(controller.onClose);
      const first = MessageAttachment(
        id: 'photo-1',
        kind: AttachmentKind.IMAGE,
        originalName: 'first.jpg',
        contentUrl: '/tmp/first.jpg',
        waveform: [],
      );
      const second = MessageAttachment(
        id: 'photo-2',
        kind: AttachmentKind.IMAGE,
        originalName: 'second.jpg',
        contentUrl: '/tmp/second.jpg',
        waveform: [],
      );
      final album = _message('album', const [
        first,
        second,
      ]).copyWith(content: 'One caption');
      controller.messagePage.value = MessagePage(
        messages: [album],
        nextCursor: null,
        hasMore: false,
      );
      controller.startAttachmentSelection(album, second);

      await controller.forwardMessage(
        controller.selectedMessages.single,
        controller.conversation.id,
      );

      final forwarded = controller.messagePage.value.messages.first;
      expect(forwarded.attachments, [second]);
      expect(forwarded.content, 'One caption');
    },
  );

  test('uses mock conversation members as the source of user identity', () {
    final controller = ChatController();
    addTearDown(controller.onClose);

    expect(controller.conversation, same(MockChatData.mekongHotel));
    expect(controller.currentUserSender.id, MockChatData.currentUserId);
    expect(controller.currentUserSender.name, 'You');
    expect(
      controller.conversation.displayNameForUser(MockChatData.hotelUserId),
      'G Mekong Hotel',
    );
    expect(controller.conversation.profile.subtitle, 'business chat');
  });

  test('recent files are newest first, deduplicated, and can be resent', () {
    final controller = ChatController();
    addTearDown(controller.onClose);

    const newest = MessageAttachment(
      id: 'file-newest',
      kind: AttachmentKind.FILE,
      originalName: 'itinerary.pdf',
      size: 1024,
      waveform: [],
      contentUrl: '/documents/itinerary.pdf',
    );
    const older = MessageAttachment(
      id: 'file-older',
      kind: AttachmentKind.FILE,
      originalName: 'tickets.zip',
      size: 2048,
      waveform: [],
      contentUrl: '/documents/tickets.zip',
    );
    const duplicate = MessageAttachment(
      id: 'file-duplicate',
      kind: AttachmentKind.FILE,
      originalName: 'itinerary.pdf',
      size: 1024,
      waveform: [],
      contentUrl: '/documents/itinerary.pdf',
    );

    controller.messagePage.value = MessagePage(
      messages: [
        _message('newest', [newest]),
        _message('older', [older, duplicate]),
      ],
      nextCursor: null,
      hasMore: false,
    );

    expect(controller.recentFileAttachments.map((file) => file.id), [
      'file-newest',
      'file-older',
    ]);

    controller.resendFileAttachment(older);

    final resent = controller.messagePage.value.messages.first;
    expect(resent.senderId, 'current-user-id');
    expect(resent.attachments.single.originalName, 'tickets.zip');
    expect(resent.attachments.single.contentUrl, '/documents/tickets.zip');
  });

  test('delete for me removes only the selected message', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final selected = _message('selected', const []);
    final remaining = _message('remaining', const []);
    controller.messagePage.value = MessagePage(
      messages: [selected, remaining],
      nextCursor: null,
      hasMore: false,
    );

    controller.deleteMessage(selected, false);

    expect(controller.messagePage.value.messages, [remaining]);
  });

  test('delete for everyone keeps a deleted placeholder', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final selected = _message('selected', const []).copyWith(isPinned: true);
    controller.messagePage.value = MessagePage(
      messages: [selected],
      nextCursor: null,
      hasMore: false,
    );
    controller.startReply(selected);

    controller.deleteMessage(selected, true);

    final deletedMessage = controller.messagePage.value.messages.single;
    expect(deletedMessage.isDeleted, isTrue);
    expect(deletedMessage.isPinned, isFalse);
    expect(controller.replyingTo.value, isNull);
  });

  test('pinning messages keeps existing pins and unpin all clears them', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final first = _message('first', const []);
    final second = _message('second', const []);
    controller.messagePage.value = MessagePage(
      messages: [first, second],
      nextCursor: null,
      hasMore: false,
    );

    controller.togglePinMessage(first);
    controller.togglePinMessage(second);

    expect(controller.pinnedMessages.map((message) => message.id), [
      'first',
      'second',
    ]);

    controller.unpinAllMessages();
    expect(controller.pinnedMessages, isEmpty);
  });

  test('forwarding to the open conversation clones the message', () async {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final original = _message('original', const []);
    controller.messagePage.value = MessagePage(
      messages: [original],
      nextCursor: null,
      hasMore: false,
    );

    await controller.forwardMessage(original, 'conversation-1');

    final forwarded = controller.messagePage.value.messages.first;
    expect(forwarded.id, startsWith('forward-'));
    expect(forwarded.senderId, 'current-user-id');
    expect(forwarded.conversationId, 'conversation-1');
  });

  test('editing an outgoing text message updates it in place', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final original = _message(
      'editable',
      const [],
    ).copyWith(senderId: 'current-user-id', content: 'Before');
    controller.messagePage.value = MessagePage(
      messages: [original],
      nextCursor: null,
      hasMore: false,
    );

    controller.startEdit(original);

    expect(controller.editingMessage.value, original);
    expect(controller.messageTextController.text, 'Before');

    controller.messageTextController.text = 'After';
    controller.sendTextMessage();

    final edited = controller.messagePage.value.messages.single;
    expect(edited.clientMessageId, original.clientMessageId);
    expect(edited.content, 'After');
    expect(edited.isEdited, isTrue);
    expect(controller.editingMessage.value, isNull);
    expect(controller.messageTextController.text, isEmpty);
  });

  test('incoming and attachment messages cannot enter edit mode', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final incoming = _message('incoming', const []).copyWith(content: 'Text');
    final outgoingFile = _message('file', const [
      MessageAttachment(
        id: 'attachment',
        kind: AttachmentKind.FILE,
        originalName: 'document.pdf',
        waveform: [],
      ),
    ]).copyWith(senderId: 'current-user-id', content: 'Caption');

    controller.startEdit(incoming);
    expect(controller.editingMessage.value, isNull);

    controller.startEdit(outgoingFile);
    expect(controller.editingMessage.value, isNull);
  });

  test('sending a location inserts an outgoing location message', () {
    final controller = ChatController();
    addTearDown(controller.onClose);

    controller.addLocalLocationMessage(
      const ChatLocation(
        latitude: 11.5564,
        longitude: 104.9282,
        title: 'Current location',
        address: 'Your current location',
      ),
    );

    final message = controller.messagePage.value.messages.single;
    expect(message.id, startsWith('local-location-'));
    expect(message.senderId, 'current-user-id');
    expect(message.location?.title, 'Current location');
    expect(message.hasLocation, isTrue);
    expect(message.attachments, isEmpty);
  });

  test('replying to a location preserves it in the reply snapshot', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final locationMessage = _message('location-reply-target', const [])
        .copyWith(
          location: const ChatLocation(
            latitude: 11.5564,
            longitude: 104.9282,
            title: 'Wat Phnom',
          ),
        );

    controller.startReply(locationMessage);
    controller.messageTextController.text = 'Meet me here';
    controller.sendTextMessage();

    final reply = controller.messagePage.value.messages.single.replyTo;
    expect(reply?.id, locationMessage.id);
    expect(reply?.location?.title, 'Wat Phnom');
    expect(reply?.attachments, isEmpty);
  });

  test('sending a voice message includes and consumes the active reply', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final repliedMessage = _message('voice-reply-target', const [
      MessageAttachment(
        id: 'replied-voice',
        kind: AttachmentKind.VOICE,
        originalName: 'original.m4a',
        waveform: [10, 20],
      ),
    ]);
    controller.startReply(repliedMessage);

    controller.addLocalVoiceMessage(
      path: '/tmp/reply-voice.m4a',
      duration: const Duration(seconds: 4),
      waveform: const [12, 48, 30],
    );

    final voiceMessage = controller.messagePage.value.messages.single;
    expect(voiceMessage.replyToId, repliedMessage.id);
    expect(voiceMessage.replyTo?.id, repliedMessage.id);
    expect(voiceMessage.replyTo?.content, isNull);
    expect(
      voiceMessage.replyTo?.attachments.single.previewLabel,
      'Voice message',
    );
    expect(voiceMessage.attachments.single.kind, AttachmentKind.VOICE);
    expect(voiceMessage.attachments.single.durationMs, 4000);
    expect(controller.replyingTo.value, isNull);
  });

  test('voice reply can remain selected until its exit animation ends', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    final repliedMessage = _message(
      'deferred-voice-reply-target',
      const [],
    ).copyWith(content: 'Keep through release');
    controller.startReply(repliedMessage);

    controller.addLocalVoiceMessage(
      path: '/tmp/deferred-reply-voice.m4a',
      duration: const Duration(seconds: 2),
      waveform: const [10, 30],
      clearReply: false,
    );

    final voiceMessage = controller.messagePage.value.messages.single;
    expect(voiceMessage.replyToId, repliedMessage.id);
    expect(controller.replyingTo.value, repliedMessage);

    controller.cancelReply();
    expect(controller.replyingTo.value, isNull);
  });

  testWidgets(
    'sticker picker toggles and focusing the message field hides it',
    (tester) async {
      final controller = ChatController();
      addTearDown(controller.onClose);
      controller.messageFocusNode.addListener(controller.messageFocusListener);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(focusNode: controller.messageFocusNode),
          ),
        ),
      );

      controller.showStickerPicker();
      expect(controller.isStickerPickerVisible.value, isTrue);

      await tester.tap(find.byType(TextField));
      await tester.pump(const Duration(milliseconds: 350));
      expect(controller.isStickerPickerVisible.value, isFalse);

      controller.messageTextController.text = 'Keep this draft';
      controller.toggleComposerPicker();
      await tester.pump();
      expect(controller.messageFocusNode.hasFocus, isFalse);
      expect(controller.isStickerPickerVisible.value, isFalse);
      expect(controller.isEmojiPickerVisible.value, isTrue);
      expect(controller.messageTextController.text, 'Keep this draft');

      controller.toggleComposerPicker();
      expect(controller.isEmojiPickerVisible.value, isFalse);
      expect(controller.isComposerTransitioningToKeyboard.value, isTrue);
      await tester.pump(const Duration(milliseconds: 350));
      expect(controller.isStickerPickerVisible.value, isFalse);
      expect(controller.isEmojiPickerVisible.value, isFalse);
      expect(controller.isComposerTransitioningToKeyboard.value, isFalse);
    },
  );

  test('composer picker uses the measured keyboard height', () {
    final controller = ChatController();
    addTearDown(controller.onClose);

    controller.rememberKeyboardHeight(286);
    expect(controller.composerPickerHeight, 286);

    controller.rememberKeyboardHeight(240);
    expect(controller.composerPickerHeight, 286);

    controller.rememberKeyboardHeight(332);
    expect(controller.composerPickerHeight, 332);
  });

  testWidgets('unfocus keeps actions collapsed until keyboard is closed', (
    tester,
  ) async {
    final controller = ChatController();
    addTearDown(controller.onClose);
    controller.messageFocusNode.addListener(controller.messageFocusListener);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TextField(focusNode: controller.messageFocusNode)),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    controller.rememberKeyboardHeight(300);

    controller.messageFocusNode.unfocus();
    await tester.pump();
    expect(controller.isComposing.value, isTrue);

    controller.rememberKeyboardHeight(80);
    await tester.pump();
    expect(controller.isComposing.value, isTrue);

    controller.rememberKeyboardHeight(0);
    await tester.pump();
    expect(controller.isComposing.value, isFalse);
  });

  testWidgets('expanding compose actions keeps the keyboard focused', (
    tester,
  ) async {
    final controller = ChatController();
    addTearDown(controller.onClose);
    controller.messageFocusNode.addListener(controller.messageFocusListener);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TextField(focusNode: controller.messageFocusNode)),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();

    controller.expandComposeActions();

    expect(controller.areComposeActionsExpanded.value, isTrue);
    expect(controller.messageFocusNode.hasFocus, isTrue);
  });

  test('expanding compose actions keeps the sticker picker open', () {
    final controller = ChatController();
    addTearDown(controller.onClose);
    controller.showStickerPicker();

    controller.expandComposeActions();

    expect(controller.areComposeActionsExpanded.value, isTrue);
    expect(controller.isStickerPickerVisible.value, isTrue);
  });
}

ChatMessage _message(String id, List<MessageAttachment> attachments) {
  return ChatMessage(
    id: id,
    clientMessageId: id,
    conversationId: 'conversation-1',
    senderId: 'user-1',
    createdAt: DateTime(2026, 8, 24),
    attachments: attachments,
    reactions: const [],
    sendingStatus: SendingStatus.delivered,
  );
}
