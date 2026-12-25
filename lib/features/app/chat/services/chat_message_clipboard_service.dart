import 'dart:convert';
import 'dart:io';

import 'package:clipboard/clipboard.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:path_provider/path_provider.dart';
import 'package:travel_project/features/app/chat/models/chat_local_media.dart';
import 'package:travel_project/features/app/chat/models/temp/chat_message.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';
import 'package:travel_project/features/app/chat/services/chat_attachment_download_manager.dart';

typedef ChatRemoteMediaLoader =
    Future<ChatLocalMedia?> Function(Uri uri, String? expectedMimeType);

class ChatMessageClipboardService {
  const ChatMessageClipboardService._();

  static _InAppMediaClipboard? _inAppMediaClipboard;

  static Future<int> copy(ChatMessage message) => copyMessages([message]);

  static Future<int> copyMessages(
    List<ChatMessage> messages, {
    @visibleForTesting bool? canWriteFiles,
  }) async {
    if (messages.isEmpty) return 0;

    _inAppMediaClipboard = null;
    final writesFiles = canWriteFiles ?? _canWriteFiles;

    final text = messages
        .map((message) => message.content?.trim() ?? '')
        .where((text) => text.isNotEmpty)
        .join('\n\n');

    final attachments = messages
        .expand((message) => message.attachments)
        .where((attachment) => attachment.hasContent)
        .toList(growable: false);

    if (attachments.isEmpty) {
      if (text.isNotEmpty) {
        await FlutterClipboard.copy(text);
      }
      return 0;
    }

    final files = await Future.wait(
      attachments.map(ChatAttachmentDownloadManager.instance.download),
    );

    if (!writesFiles && attachments.any((attachment) => attachment.isVideo)) {
      final clipboardText = text.isNotEmpty
          ? text
          : attachments
                .where((attachment) => attachment.isVideo)
                .map((attachment) => attachment.contentUrl!.trim())
                .join('\n');
      final token =
          '${DateTime.now().microsecondsSinceEpoch}-${messages.map((message) => message.id).join('-')}';
      final html =
          '<span data-khreview-clipboard="$token">'
          '${htmlEscape.convert(clipboardText)}</span>';
      await FlutterClipboard.copyRichText(text: clipboardText, html: html);
      _inAppMediaClipboard = _InAppMediaClipboard(
        token: token,
        text: text.isEmpty ? null : text,
        media: [
          for (var index = 0; index < attachments.length; index++)
            if (_isMedia(attachments[index]))
              _localMediaForAttachment(attachments[index], files[index]),
        ],
      );
      return _inAppMediaClipboard!.media.length;
    }

    // Desktop files
    if (writesFiles) {
      final success = await Pasteboard.writeFiles(
        files.map((file) => file.path).toList(),
      );

      return success ? attachments.where(_isMedia).length : 0;
    }

    final imageIndex = attachments.indexWhere(_isImage);

    if (imageIndex == -1) {
      if (text.isNotEmpty) {
        await FlutterClipboard.copy(text);
      }
      return 0;
    }

    final attachment = attachments[imageIndex];
    final bytes = await files[imageIndex].readAsBytes();

    // PNG can keep text + image
    if (_isPng(attachment) && text.isNotEmpty) {
      await FlutterClipboard.copyMultiple({
        'text/plain': text,
        'image/png': bytes,
      });
    } else {
      await Pasteboard.writeImage(bytes);
    }

    return 1;
  }

  static Future<int> copyAttachment(MessageAttachment attachment) async {
    final file = await ChatAttachmentDownloadManager.instance.download(
      attachment,
    );

    if (_canWriteFiles) {
      final success = await Pasteboard.writeFiles([file.path]);
      return success ? 1 : 0;
    }

    if (_isImage(attachment)) {
      final bytes = await file.readAsBytes();

      if (_isPng(attachment)) {
        await FlutterClipboard.copyImage(bytes);
      } else {
        await Pasteboard.writeImage(bytes);
      }

      return 1;
    }

    if (kDebugMode) {
      debugPrint(
        'CHAT_CLIPBOARD: Unsupported copy: ${attachment.originalName}',
      );
    }

    return 0;
  }

  static Future<ChatClipboardPastePayload> readPastePayload({
    ChatRemoteMediaLoader? remoteMediaLoader,
  }) async {
    final clipboard = await _readRichClipboard();
    final inAppClipboard = _inAppMediaClipboard;
    if (inAppClipboard != null &&
        _inAppClipboardToken(clipboard.html) == inAppClipboard.token) {
      final filesStillExist = await Future.wait(
        inAppClipboard.media.map((item) => File(item.path).exists()),
      );
      if (filesStillExist.every((exists) => exists)) {
        return ChatClipboardPastePayload(
          text: inAppClipboard.text,
          media: inAppClipboard.media,
        );
      }
    }
    _inAppMediaClipboard = null;

    var text = clipboard.text;
    final media = <ChatLocalMedia>[];

    final paths = <String>{
      ...clipboard.files,
      ...await _readFiles(),
    }.toList(growable: false);

    for (var i = 0; i < paths.length; i++) {
      final item = await _readMediaFile(paths[i], i);

      if (item != null) {
        media.add(item);
      }
    }

    // Avoid duplicate image when the clipboard also exposes it as a file.
    if (media.isEmpty) {
      final image = clipboard.image ?? await _readImage();

      if (image != null) {
        final item = await _saveImage(image);

        if (item != null) {
          media.add(item);
        }
      }
    }

    if (media.isEmpty) {
      final source = _remoteMediaSource(text: text, html: clipboard.html);
      if (source != null) {
        final loader = remoteMediaLoader ?? _downloadRemoteMedia;
        final item = await loader(source.uri, source.expectedMimeType);
        if (item != null) {
          media.add(item);
          if (text?.trim() == source.uri.toString()) text = null;
        }
      }
    }

    return ChatClipboardPastePayload(text: text, media: media);
  }
}

String? _inAppClipboardToken(String? html) {
  if (html == null || html.isEmpty) return null;
  return RegExp(
    r'''\bdata-khreview-clipboard\s*=\s*["']([^"']+)["']''',
    caseSensitive: false,
  ).firstMatch(html)?.group(1);
}

ChatLocalMedia _localMediaForAttachment(
  MessageAttachment attachment,
  File file,
) {
  final extension = attachment.fileExtension.toLowerCase();
  final mimeType = _isSupportedMediaMimeType(attachment.mimeType)
      ? attachment.mimeType!.toLowerCase()
      : _mimeType(extension) ??
            (attachment.isVideo ? 'video/mp4' : 'image/jpeg');
  final fallbackExtension = _extensionForMimeType(mimeType);
  final name = _safeName(
    attachment.originalName,
    fallback: 'copied-media.$fallbackExtension',
  );
  return ChatLocalMedia(path: file.path, name: name, mimeType: mimeType);
}

Future<_RichClipboardPayload> _readRichClipboard() async {
  try {
    final data = await FlutterClipboard.pasteRichText();
    final text = data.text?.trim().isEmpty == true ? null : data.text;
    return _RichClipboardPayload(
      text: text,
      html: data.html,
      image: data.imageBytes,
      files: data.filePaths ?? const [],
    );
  } catch (_) {
    return _RichClipboardPayload(text: await _readText());
  }
}

_RemoteMediaSource? _remoteMediaSource({String? text, String? html}) {
  if (html != null && html.isNotEmpty) {
    final tagPattern = RegExp(
      r'<(img|video|source)\b[^>]*>',
      caseSensitive: false,
    );
    final sourcePattern = RegExp(
      r'''\bsrc\s*=\s*["']([^"']+)["']''',
      caseSensitive: false,
    );
    final typePattern = RegExp(
      r'''\btype\s*=\s*["']([^"']+)["']''',
      caseSensitive: false,
    );

    for (final tagMatch in tagPattern.allMatches(html)) {
      final tag = tagMatch.group(0)!;
      final source = sourcePattern.firstMatch(tag)?.group(1);
      final uri = _httpUri(source);
      if (uri == null) continue;

      final declaredType = typePattern.firstMatch(tag)?.group(1)?.toLowerCase();
      final extensionType = _mimeType(_extension(uri.path));
      final tagName = tagMatch.group(1)!.toLowerCase();
      final expectedType =
          declaredType?.startsWith('image/') == true ||
              declaredType?.startsWith('video/') == true
          ? declaredType
          : extensionType ??
                switch (tagName) {
                  'img' => 'image/*',
                  'video' => 'video/*',
                  _ => null,
                };
      if (expectedType != null) {
        return _RemoteMediaSource(uri, expectedType);
      }
    }
  }

  final uri = _httpUri(text?.trim());
  if (uri == null) return null;
  final mimeType = _mimeType(_extension(uri.path));
  if (mimeType == null) return null;
  return _RemoteMediaSource(uri, mimeType);
}

Uri? _httpUri(String? value) {
  if (value == null || value.isEmpty) return null;
  final normalized = value.replaceAll('&amp;', '&');
  final uri = Uri.tryParse(normalized);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    return null;
  }
  return uri;
}

Future<ChatLocalMedia?> _downloadRemoteMedia(
  Uri uri,
  String? expectedMimeType,
) async {
  File? partialFile;
  try {
    final directory = await getTemporaryDirectory();
    partialFile = File(
      '${directory.path}/chat-paste-${DateTime.now().microsecondsSinceEpoch}.download',
    );
    final response = await Dio().download(
      uri.toString(),
      partialFile.path,
      options: Options(
        followRedirects: true,
        receiveTimeout: const Duration(minutes: 2),
        sendTimeout: const Duration(seconds: 20),
        headers: const {'Accept': 'image/*,video/*'},
      ),
    );
    final headerType = response.headers
        .value(Headers.contentTypeHeader)
        ?.split(';')
        .first
        .trim()
        .toLowerCase();
    final mimeType = await _downloadedMediaMimeType(
      partialFile,
      uri: response.realUri,
      headerType: headerType,
      expectedType: expectedMimeType,
    );
    if (mimeType == null) {
      await partialFile.delete();
      return null;
    }

    final extension = _extensionForMimeType(mimeType);
    final urlName = uri.pathSegments.isEmpty ? '' : uri.pathSegments.last;
    final urlExtension = _extension(urlName);
    final hasMatchingExtension = _mimeType(urlExtension) == mimeType;
    final name = _safeName(
      hasMatchingExtension ? urlName : null,
      fallback:
          'pasted-media-${DateTime.now().microsecondsSinceEpoch}.$extension',
    );
    final file = await partialFile.rename('${directory.path}/$name');
    return ChatLocalMedia(path: file.path, name: name, mimeType: mimeType);
  } catch (error) {
    if (partialFile != null && await partialFile.exists()) {
      await partialFile.delete();
    }
    if (kDebugMode) {
      debugPrint('CHAT_CLIPBOARD: Remote media download failed: $error');
    }
    return null;
  }
}

Future<String?> _downloadedMediaMimeType(
  File file, {
  required Uri uri,
  String? headerType,
  String? expectedType,
}) async {
  if (_isSupportedMediaMimeType(headerType)) return headerType;
  if (_isSupportedMediaMimeType(expectedType) &&
      !expectedType!.endsWith('/*')) {
    return expectedType;
  }
  final extensionType = _mimeType(_extension(uri.path));
  if (extensionType != null) return extensionType;

  final bytes = await file
      .openRead(0, 16)
      .fold<List<int>>(<int>[], (buffer, chunk) => buffer..addAll(chunk));
  if (bytes.length >= 4 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4e &&
      bytes[3] == 0x47) {
    return 'image/png';
  }
  if (bytes.length >= 3 &&
      bytes[0] == 0xff &&
      bytes[1] == 0xd8 &&
      bytes[2] == 0xff) {
    return 'image/jpeg';
  }
  if (bytes.length >= 12 &&
      bytes[4] == 0x66 &&
      bytes[5] == 0x74 &&
      bytes[6] == 0x79 &&
      bytes[7] == 0x70) {
    return 'video/mp4';
  }
  return null;
}

bool _isSupportedMediaMimeType(String? value) =>
    value?.startsWith('image/') == true || value?.startsWith('video/') == true;

String _extensionForMimeType(String mimeType) => switch (mimeType) {
  'image/jpeg' => 'jpg',
  'image/gif' => 'gif',
  'image/webp' => 'webp',
  'image/heic' => 'heic',
  'image/heif' => 'heif',
  'video/quicktime' => 'mov',
  'video/x-m4v' => 'm4v',
  'video/x-msvideo' => 'avi',
  'video/mpeg' => 'mpeg',
  'video/webm' => 'webm',
  'video/mp4' => 'mp4',
  _ => 'png',
};

class _RichClipboardPayload {
  const _RichClipboardPayload({
    this.text,
    this.html,
    this.image,
    this.files = const [],
  });

  final String? text;
  final String? html;
  final Uint8List? image;
  final List<String> files;
}

class _RemoteMediaSource {
  const _RemoteMediaSource(this.uri, this.expectedMimeType);

  final Uri uri;
  final String expectedMimeType;
}

class _InAppMediaClipboard {
  const _InAppMediaClipboard({
    required this.token,
    required this.text,
    required this.media,
  });

  final String token;
  final String? text;
  final List<ChatLocalMedia> media;
}

class ChatClipboardPastePayload {
  const ChatClipboardPastePayload({this.media = const [], this.text});

  final List<ChatLocalMedia> media;
  final String? text;
}

Future<String?> _readText() async {
  try {
    final text = await FlutterClipboard.paste();
    return text.trim().isEmpty ? null : text;
  } catch (_) {
    return null;
  }
}

Future<Uint8List?> _readImage() async {
  try {
    final bytes = await FlutterClipboard.pasteImage();

    if (bytes != null && bytes.isNotEmpty) {
      return bytes;
    }
  } catch (_) {}

  try {
    final bytes = await Pasteboard.image;

    if (bytes != null && bytes.isNotEmpty) {
      return bytes;
    }
  } catch (_) {}

  return null;
}

Future<List<String>> _readFiles() async {
  if (!_canReadFiles) return const [];

  try {
    return await Pasteboard.files();
  } catch (_) {
    return const [];
  }
}

Future<ChatLocalMedia?> _readMediaFile(String path, int index) async {
  try {
    final source = File(path);

    if (!await source.exists()) {
      return null;
    }

    final name = source.uri.pathSegments.last;
    final extension = _extension(name);

    if (!_mediaExtensions.contains(extension)) {
      return null;
    }

    final mimeType = _mimeType(extension);

    if (mimeType == null) {
      return null;
    }

    final directory = await getTemporaryDirectory();
    final safeName = _safeName(
      name,
      fallback: 'pasted-media-$index.$extension',
    );

    final file = File(
      '${directory.path}/chat-paste-'
      '${DateTime.now().microsecondsSinceEpoch}-'
      '$index-$safeName',
    );

    await source.copy(file.path);

    return ChatLocalMedia(path: file.path, name: safeName, mimeType: mimeType);
  } catch (error) {
    if (kDebugMode) {
      debugPrint('CHAT_CLIPBOARD: File read failed: $error');
    }

    return null;
  }
}

Future<ChatLocalMedia?> _saveImage(Uint8List bytes) async {
  try {
    final format = _detectImageFormat(bytes);
    final directory = await getTemporaryDirectory();

    final name =
        'pasted-image-${DateTime.now().microsecondsSinceEpoch}'
        '.${format.extension}';

    final file = File('${directory.path}/$name');

    await file.writeAsBytes(bytes, flush: true);

    return ChatLocalMedia(
      path: file.path,
      name: name,
      mimeType: format.mimeType,
    );
  } catch (error) {
    if (kDebugMode) {
      debugPrint('CHAT_CLIPBOARD: Image save failed: $error');
    }

    return null;
  }
}

bool get _canReadFiles =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android || _canWriteFiles);

bool get _canWriteFiles =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux);

bool _isImage(MessageAttachment attachment) {
  final mime = attachment.mimeType?.toLowerCase() ?? '';
  final ext = attachment.fileExtension.toLowerCase();

  return mime.startsWith('image/') || _imageExtensions.contains(ext);
}

bool _isPng(MessageAttachment attachment) {
  return attachment.mimeType?.toLowerCase() == 'image/png' ||
      attachment.fileExtension.toLowerCase() == 'png';
}

bool _isMedia(MessageAttachment attachment) {
  final mime = attachment.mimeType?.toLowerCase() ?? '';
  final ext = attachment.fileExtension.toLowerCase();

  return mime.startsWith('image/') ||
      mime.startsWith('video/') ||
      _mediaExtensions.contains(ext);
}

String _extension(String name) {
  final index = name.lastIndexOf('.');

  if (index == -1 || index == name.length - 1) {
    return '';
  }

  return name.substring(index + 1).toLowerCase();
}

String _safeName(String? value, {required String fallback}) {
  final name = value?.trim() ?? '';

  if (name.isEmpty) {
    return fallback;
  }

  return name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
}

String? _mimeType(String extension) {
  return switch (extension) {
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'gif' => 'image/gif',
    'webp' => 'image/webp',
    'heic' => 'image/heic',
    'heif' => 'image/heif',
    'mp4' => 'video/mp4',
    'mov' => 'video/quicktime',
    'm4v' => 'video/x-m4v',
    'avi' => 'video/x-msvideo',
    'mpeg' || 'mpg' => 'video/mpeg',
    'webm' => 'video/webm',
    _ => null,
  };
}

_DetectedImageFormat _detectImageFormat(Uint8List bytes) {
  if (bytes.length >= 4 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return const _DetectedImageFormat('png', 'image/png');
  }

  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return const _DetectedImageFormat('jpg', 'image/jpeg');
  }

  if (bytes.length >= 4 &&
      bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x38) {
    return const _DetectedImageFormat('gif', 'image/gif');
  }

  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return const _DetectedImageFormat('webp', 'image/webp');
  }

  return const _DetectedImageFormat('png', 'image/png');
}

class _DetectedImageFormat {
  const _DetectedImageFormat(this.extension, this.mimeType);

  final String extension;
  final String mimeType;
}

const _imageExtensions = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'heif'};

const _mediaExtensions = {
  ..._imageExtensions,
  'mp4',
  'mov',
  'm4v',
  'avi',
  'mpeg',
  'mpg',
  'webm',
};
