import 'package:flutter/material.dart';

class ChatThread {
  const ChatThread({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.message,
    required this.time,
    required this.initials,
    required this.avatarColors,
    this.unreadCount = 0,
    this.isOnline = false,
    this.isLastMessageMine = false,
    this.isLastMessageSeen = false,
    this.icon,
  });

  final String id;
  final String name;
  final String avatarUrl;
  final String message;
  final String time;
  final String initials;
  final List<Color> avatarColors;
  final int unreadCount;
  final bool isOnline;
  final bool isLastMessageMine;
  final bool isLastMessageSeen;
  final IconData? icon;
}
