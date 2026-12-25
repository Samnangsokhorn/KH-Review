enum AttachmentKind {
  IMAGE,
  VIDEO,
  FILE,
  VOICE,
  STICKER,
  UNKNOWN;

  static AttachmentKind fromJson(String? value) {
    final normalizedValue = value?.trim().toUpperCase();
    return AttachmentKind.values.firstWhere(
      (kind) => kind.name == normalizedValue,
      orElse: () => AttachmentKind.UNKNOWN,
    );
  }
}
