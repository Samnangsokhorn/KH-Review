enum ConversationMemberRole {
  MEMBER,
  ADMIN,
  OWNER,
  UNKNOWN;

  static ConversationMemberRole fromJson(String? value) {
    return ConversationMemberRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => ConversationMemberRole.UNKNOWN,
    );
  }
}
