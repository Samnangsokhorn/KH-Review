import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:travel_project/features/app/chat/models/mock_chat_data.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/conversation.dart';
import 'package:travel_project/features/app/chat/models/temp/message_page.dart';
import 'package:travel_project/core/utils/enum/sending_status.dart';

class ChatRepository {
  final Map<String, List<ChatMessage>> _messagesByConversation = {};

  static const String _mockFilePath =
      'assets/mock/chat_mock_valid_media_urls.json';

  static const String _unavailableGoogleMediaPrefix =
      'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/';

  static const List<String> _mockImageUrls = [
    'https://picsum.photos/id/10/1200/800',
    'https://picsum.photos/id/29/1200/800',
    'https://picsum.photos/id/42/1200/800',
  ];

  static const List<String> _mockVideoUrls = [
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
  ];

  static const String _daraConversationId =
      'bd106ff9-965a-40ba-a8b5-08bc6aad599e';

  static const String _nikaConversationId =
      '86a72547-9333-4da7-bcdc-d6b991d90591';

  Future<ChatMessage> sendMessage({required ChatMessage message}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final now = DateTime.now().toUtc();

    final json = Map<String, dynamic>.from(message.toJson())
      ..['id'] = message.id.trim().isEmpty
          ? 'mock-message-${now.microsecondsSinceEpoch}'
          : message.id
      ..['createdAt'] = now.toIso8601String()
      ..['sendingStatus'] = SendingStatus.delivered.name;

    final savedMessage = ChatMessage.fromJson(json);

    final messages = _messagesByConversation.putIfAbsent(
      message.conversationId,
      () => [],
    );

    messages.insert(0, savedMessage);

    return savedMessage;
  }

  Future<MessagePage> fetchMessagePage({
    required String conversationId,
    required String userId,
    String? nextCursor,
    int limit = 36,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final messages = await _getMessages(
      conversationId: conversationId,
      userId: userId,
    );

    final startIndex = _decodeCursor(nextCursor);

    if (startIndex >= messages.length) {
      return const MessagePage(messages: [], nextCursor: null, hasMore: false);
    }

    final calculatedEnd = startIndex + limit;

    final endIndex = calculatedEnd > messages.length
        ? messages.length
        : calculatedEnd;

    final pageMessages = messages.sublist(startIndex, endIndex);

    final hasMore = endIndex < messages.length;

    return MessagePage(
      messages: pageMessages,
      nextCursor: hasMore ? 'mock:$endIndex' : null,
      hasMore: hasMore,
    );
  }

  Future<List<ChatMessage>> _loadMockMessages({
    required String conversationId,
    required String currentUserId,
  }) async {
    final jsonString = await rootBundle.loadString(_mockFilePath);

    final json = await compute(_decodeMockMessages, jsonString);

    final data = json['data'] as List<dynamic>;

    final currentUser = _userForConversation(conversationId, currentUserId);
    final otherUser = _otherUserForConversation(conversationId);

    final messages = data.map((item) {
      final messageJson = Map<String, dynamic>.from(item as Map);

      _replaceUnavailableMockMedia(messageJson);

      //
      // The JSON file uses:
      //
      // user_001 = current user
      // user_002 = other user
      //
      final originalSenderId = messageJson['senderId'] as String?;

      if (originalSenderId == 'user_001') {
        messageJson['senderId'] = currentUser['id'];
        messageJson['sender'] = currentUser;
      } else {
        messageJson['senderId'] = otherUser['id'];

        messageJson['sender'] = otherUser;
      }

      //
      // Replace the mock conversation ID with the
      // conversation currently being opened.
      //
      messageJson['conversationId'] = conversationId;

      _mapReplyUser(messageJson, currentUser, otherUser);

      _mapReactionUsers(messageJson, currentUser, otherUser);

      return ChatMessage.fromJson(messageJson);
    }).toList();

    //
    // Latest mock JSON is stored oldest → newest.
    //
    // Your chat repository expects newest → oldest.
    //
    return messages.reversed.toList();
  }

  void _replaceUnavailableMockMedia(Map<String, dynamic> message) {
    void replaceAttachments(dynamic rawAttachments) {
      if (rawAttachments is! List) return;

      for (final rawAttachment in rawAttachments) {
        if (rawAttachment is! Map) continue;

        final attachment = rawAttachment.cast<String, dynamic>();
        final url = attachment['contentUrl'];
        if (url is! String || !url.startsWith(_unavailableGoogleMediaPrefix)) {
          continue;
        }

        final kind = attachment['kind'];
        final id = attachment['id'] as String? ?? url;
        final stableIndex = id.codeUnits.fold<int>(
          0,
          (sum, unit) => sum + unit,
        );
        if (kind == 'VIDEO') {
          attachment['contentUrl'] =
              _mockVideoUrls[stableIndex % _mockVideoUrls.length];
          attachment['thumbnailUrl'] =
              _mockImageUrls[stableIndex % _mockImageUrls.length];
        } else if (kind == 'IMAGE') {
          attachment['contentUrl'] =
              _mockImageUrls[stableIndex % _mockImageUrls.length];
        }
      }
    }

    replaceAttachments(message['attachments']);
    final reply = message['replyTo'];
    if (reply is Map) replaceAttachments(reply['attachments']);
  }

  void _mapReplyUser(
    Map<String, dynamic> message,
    Map<String, dynamic> currentUser,
    Map<String, dynamic> otherUser,
  ) {
    final rawReply = message['replyTo'];

    if (rawReply is! Map) {
      return;
    }

    final reply = Map<String, dynamic>.from(rawReply);

    final rawSender = reply['sender'];

    if (rawSender is Map) {
      final sender = Map<String, dynamic>.from(rawSender);

      final senderId = sender['id'];

      if (senderId == 'user_001') {
        reply['sender'] = currentUser;
      } else if (senderId == 'user_002') {
        reply['sender'] = otherUser;
      }
    }

    message['replyTo'] = reply;
  }

  void _mapReactionUsers(
    Map<String, dynamic> message,
    Map<String, dynamic> currentUser,
    Map<String, dynamic> otherUser,
  ) {
    final reactions = message['reactions'];

    if (reactions is! List) {
      return;
    }

    message['reactions'] = reactions.map((item) {
      final reaction = Map<String, dynamic>.from(item as Map);

      if (reaction['userId'] == 'user_001') {
        reaction['userId'] = currentUser['id'];
        reaction['user'] = currentUser;
      } else if (reaction['userId'] == 'user_002') {
        reaction['userId'] = otherUser['id'];
        reaction['user'] = otherUser;
      }

      return reaction;
    }).toList();
  }

  Future<List<Conversation>> fetchConversations({
    required String userId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final conversations = [
      _createConversationJson(
        conversationId: _daraConversationId,
        currentUserId: userId,
        otherUser: const {
          'id': '2167f840-7f64-42bf-9431-5fbd345f4bc7',
          'username': 'dara',
          'displayName': 'Dara',
          'avatarUrl': null,
        },
        unreadCount: 3,
      ),
      _createConversationJson(
        conversationId: _nikaConversationId,
        currentUserId: userId,
        otherUser: const {
          'id': '4d91c718-f56d-49a5-ad8b-425891e5091d',
          'username': 'nika',
          'displayName': 'Nika',
          'avatarUrl': null,
        },
        unreadCount: 0,
      ),
    ];

    final result = <Conversation>[];

    for (final conversationJson in conversations) {
      final conversationId = conversationJson['id'] as String;

      final messages = await _getMessages(
        conversationId: conversationId,
        userId: userId,
      );

      conversationJson['messages'] = messages.isNotEmpty
          ? [messages.first.toJson()]
          : <Map<String, dynamic>>[];

      result.add(Conversation.fromJson(conversationJson));
    }

    return result;
  }

  Future<List<ChatMessage>> _getMessages({
    required String conversationId,
    required String userId,
  }) async {
    final cached = _messagesByConversation[conversationId];

    if (cached != null) {
      return cached;
    }

    final messages = await _loadMockMessages(
      conversationId: conversationId,
      currentUserId: userId,
    );

    _messagesByConversation[conversationId] = messages;

    return messages;
  }

  Map<String, dynamic> _createConversationJson({
    required String conversationId,
    required String currentUserId,
    required Map<String, dynamic> otherUser,
    required int unreadCount,
  }) {
    final now = DateTime.now().toUtc().toIso8601String();

    final otherUserId = otherUser['id'] as String;

    final username = otherUser['username'] as String;

    final displayName = otherUser['displayName'] as String?;

    return {
      'id': conversationId,
      'type': 'DIRECT',
      'createdAt': now,
      'updatedAt': now,
      'groupId': null,
      'group': null,
      'members': [
        {
          'id': 'mock-member-$currentUserId',
          'userId': currentUserId,
          'role': 'MEMBER',
          'joinedAt': now,
          'lastReadMessageId': null,
          'user': {
            'id': currentUserId,
            'username': 'me',
            'displayName': 'You',
            'avatarUrl': null,
          },
        },
        {
          'id': 'mock-member-$otherUserId',
          'userId': otherUserId,
          'role': 'MEMBER',
          'joinedAt': now,
          'lastReadMessageId': null,
          'user': otherUser,
        },
      ],
      'messages': <Map<String, dynamic>>[],
      'profile': {
        'name': displayName?.trim().isNotEmpty == true ? displayName : username,
        'imageUrl': otherUser['avatarUrl'],
        'subtitle': 'direct chat',
      },
      'unreadCount': unreadCount,
    };
  }

  Map<String, dynamic> _otherUserForConversation(String conversationId) {
    if (conversationId == MockChatData.mekongHotelConversationId ||
        conversationId == MockChatData.bestCoffeeConversationId) {
      final conversation = MockChatData.conversationForThread(conversationId);
      return conversation.members
          .firstWhere((member) => member.userId != MockChatData.currentUserId)
          .user
          .toJson();
    }

    if (conversationId == _nikaConversationId) {
      return const {
        'id': '4d91c718-f56d-49a5-ad8b-425891e5091d',
        'username': 'nika',
        'displayName': 'Nika',
        'avatarUrl': null,
      };
    }

    return const {
      'id': '2167f840-7f64-42bf-9431-5fbd345f4bc7',
      'username': 'dara',
      'displayName': 'Dara',
      'avatarUrl': null,
    };
  }

  Map<String, dynamic> _userForConversation(
    String conversationId,
    String userId,
  ) {
    if (conversationId == MockChatData.mekongHotelConversationId ||
        conversationId == MockChatData.bestCoffeeConversationId) {
      final member = MockChatData.conversationForThread(
        conversationId,
      ).memberForUser(userId);
      if (member != null) return member.user.toJson();
    }

    return {
      'id': userId,
      'username': 'me',
      'displayName': 'You',
      'avatarUrl': null,
    };
  }

  int _decodeCursor(String? cursor) {
    if (cursor == null || cursor.isEmpty) {
      return 0;
    }

    return int.tryParse(cursor.replaceFirst('mock:', '')) ?? 0;
  }
}

Map<String, dynamic> _decodeMockMessages(String source) {
  return jsonDecode(source) as Map<String, dynamic>;
}
