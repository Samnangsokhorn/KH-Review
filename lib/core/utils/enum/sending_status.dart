enum SendingStatus {
  sending,
  failed,
  delivered;

  static SendingStatus fromJson(String? value) {
    final normalizedValue = value?.trim().toLowerCase();

    return values.firstWhere(
      (status) => status.name == normalizedValue,
      orElse: () => SendingStatus.delivered,
    );
  }
}
