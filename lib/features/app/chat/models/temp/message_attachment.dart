import 'package:travel_project/core/utils/enum/attachment_kind.dart';

class MessageAttachment {
  const MessageAttachment({
    required this.id,
    required this.kind,
    required this.originalName,
    required this.waveform,
    this.mimeType,
    this.size,
    this.durationMs,
    this.width,
    this.height,
    this.createdAt,
    this.contentUrl,
    this.thumbnailUrl,
  });

  final String id;
  final AttachmentKind kind;
  final String originalName;

  final String? mimeType;
  final int? size;
  final int? durationMs;
  final int? width;
  final int? height;
  final List<int> waveform;
  final DateTime? createdAt;
  final String? contentUrl;
  final String? thumbnailUrl;

  factory MessageAttachment.fromJson(Map<String, dynamic> json) {
    return MessageAttachment(
      id: json['id'] as String,
      kind: AttachmentKind.fromJson(json['kind'] as String?),
      originalName: json['originalName'] as String? ?? '',
      mimeType: json['mimeType'] as String?,
      size: (json['size'] as num?)?.toInt(),
      durationMs: (json['durationMs'] as num?)?.toInt(),
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      waveform: (json['waveform'] as List<dynamic>? ?? const [])
          .whereType<num>()
          .map((value) => value.toInt())
          .toList(),
      createdAt: _parseDateTime(json['createdAt']),
      contentUrl: json['contentUrl'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kind': kind.name,
      'originalName': originalName,
      'mimeType': mimeType,
      'size': size,
      'durationMs': durationMs,
      'width': width,
      'height': height,
      'waveform': waveform,
      'createdAt': createdAt?.toUtc().toIso8601String(),
      'contentUrl': contentUrl,
      'thumbnailUrl': thumbnailUrl,
    };
  }

  bool get isSticker => kind == AttachmentKind.STICKER;

  bool get isImage => kind == AttachmentKind.IMAGE;

  bool get isVideo => kind == AttachmentKind.VIDEO;

  bool get isMedia => isImage || isVideo;

  bool get isGif =>
      isImage &&
      (mimeType?.toLowerCase() == 'image/gif' ||
          originalName.toLowerCase().endsWith('.gif'));

  bool get hasContent => contentUrl?.trim().isNotEmpty ?? false;

  bool get isNetworkContent {
    final uri = Uri.tryParse(contentUrl?.trim() ?? '');
    return uri?.scheme == 'http' || uri?.scheme == 'https';
  }

  String get previewLabel => switch (kind) {
    AttachmentKind.IMAGE => isGif ? 'GIF' : 'Photo',
    AttachmentKind.VIDEO => 'Video',
    AttachmentKind.VOICE => 'Voice message',
    AttachmentKind.STICKER => 'Sticker',
    AttachmentKind.FILE => originalName.isEmpty ? 'File' : originalName,
    AttachmentKind.UNKNOWN => 'Attachment',
  };

  String get fileExtension {
    final dotIndex = originalName.lastIndexOf('.');
    if (dotIndex < 0 || dotIndex == originalName.length - 1) return '';
    return originalName.substring(dotIndex + 1).toUpperCase();
  }

  String get formattedSize {
    final bytes = size;
    if (bytes == null || bytes < 0) return '';
    if (bytes < 1024) return '$bytes B';

    final kilobytes = bytes / 1024;
    if (kilobytes < 1024) return '${kilobytes.toStringAsFixed(1)} KB';

    final megabytes = kilobytes / 1024;
    if (megabytes < 1024) return '${megabytes.toStringAsFixed(1)} MB';

    return '${(megabytes / 1024).toStringAsFixed(1)} GB';
  }
}

DateTime? _parseDateTime(dynamic value) {
  if (value is! String || value.isEmpty) {
    return null;
  }

  return DateTime.tryParse(value);
}
