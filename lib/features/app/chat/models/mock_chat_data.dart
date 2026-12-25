import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:travel_project/features/app/chat/models/temp/conversation.dart';

abstract final class MockChatData {
  static const conversationAssetPath =
      'assets/mock/chat_mock_conversations.json';
  static const currentUserId = 'current-user-id';
  static const mekongHotelConversationId = 'conversation-1';
  static const bestCoffeeConversationId = 'best-coffee';
  static const hotelUserId = 'g-mekong-hotel-user';
  static const hotelImageUrl =
      'https://images.pexels.com/photos/39035671/pexels-photo-39035671.jpeg';
  static const coffeeUserId = 'best-coffee-user';
  static const coffeeImageUrl = 'https://i.pravatar.cc/320?u=fake@pravatar.com';

  static List<Conversation> _conversations = const [];

  static List<Conversation> get conversations =>
      List<Conversation>.unmodifiable(_conversations);

  static Conversation get mekongHotel =>
      conversationForThread(mekongHotelConversationId);

  static Conversation get bestCoffee =>
      conversationForThread(bestCoffeeConversationId);

  static Future<void> initialize({AssetBundle? bundle}) async {
    final jsonString = await (bundle ?? rootBundle).loadString(
      conversationAssetPath,
    );
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    final data = json['data'] as List<dynamic>? ?? const [];

    _conversations = data
        .map(
          (item) =>
              Conversation.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(growable: false);
  }

  static Conversation conversationForThread(String threadId) {
    if (_conversations.isEmpty) {
      throw StateError(
        'MockChatData.initialize() must complete before reading conversations.',
      );
    }

    return _conversations.firstWhere(
      (conversation) => conversation.id == threadId,
      orElse: () => _conversations.first,
    );
  }
}
