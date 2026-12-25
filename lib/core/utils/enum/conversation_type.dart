enum ConversationType {
  DIRECT,
  GROUP,
  UNKNOWN;

  static ConversationType fromJson(String? value) {
    return ConversationType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => ConversationType.UNKNOWN,
    );
  }
}
