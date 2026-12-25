import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:travel_project/features/app/chat/models/temp/message_attachment.dart';

enum ChatDownloadStatus { checking, idle, downloading, cached, failed }

enum ChatSaveResult { saved, cancelled, permissionDenied }

enum ChatSaveDestination { gallery, locationPicker }

class ChatDownloadEntry extends ChangeNotifier {
  ChatDownloadEntry._({required this.attachment});

  final MessageAttachment attachment;

  ChatDownloadStatus status = ChatDownloadStatus.checking;
  double? progress;
  File? file;
  Object? error;
  Future<File>? operation;
  Future<void>? restoreOperation;

  void _update({
    ChatDownloadStatus? status,
    double? progress,
    bool clearProgress = false,
    File? file,
    bool clearFile = false,
    Object? error,
    bool clearError = false,
  }) {
    this.status = status ?? this.status;
    if (clearProgress) {
      this.progress = null;
    } else if (progress != null) {
      this.progress = progress;
    }
    if (clearFile) {
      this.file = null;
    } else if (file != null) {
      this.file = file;
    }
    if (clearError) {
      this.error = null;
    } else if (error != null) {
      this.error = error;
    }
    notifyListeners();
  }
}

class ChatAttachmentDownloadManager {
  ChatAttachmentDownloadManager._();

  static final ChatAttachmentDownloadManager instance =
      ChatAttachmentDownloadManager._();

  CacheManager? _cacheManagerInstance;

  CacheManager get _cacheManager => _cacheManagerInstance ??= CacheManager(
    Config(
      'kh-review-chat-attachments',
      stalePeriod: const Duration(days: 30),
      maxNrOfCacheObjects: 200,
    ),
  );
  final Map<String, ChatDownloadEntry> _entries = {};

  ChatDownloadEntry entryFor(MessageAttachment attachment) {
    final key = _keyFor(attachment);
    return _entries.putIfAbsent(key, () {
      final entry = ChatDownloadEntry._(attachment: attachment);
      entry.restoreOperation = _restore(entry);
      return entry;
    });
  }

  Future<File> download(MessageAttachment attachment) {
    final entry = entryFor(attachment);
    final activeOperation = entry.operation;
    if (activeOperation != null) return activeOperation;

    final operation = _download(entry);
    entry.operation = operation;
    unawaited(
      operation.then<void>(
        (_) {
          if (identical(entry.operation, operation)) entry.operation = null;
        },
        onError: (Object _, StackTrace __) {
          if (identical(entry.operation, operation)) entry.operation = null;
        },
      ),
    );
    return operation;
  }

  Future<ChatSaveResult> saveToDevice(MessageAttachment attachment) async {
    final source = await download(attachment);
    final destination = destinationFor(
      attachment: attachment,
      isMobile: Platform.isIOS || Platform.isAndroid,
    );

    if (destination == ChatSaveDestination.gallery) {
      if (Platform.isIOS) {
        final permission = await PhotoManager.requestPermissionExtend(
          requestOption: const PermissionRequestOption(
            iosAccessLevel: IosAccessLevel.addOnly,
          ),
        );
        if (!permission.hasAccess) return ChatSaveResult.permissionDenied;
      }

      final galleryFile = await _fileWithOriginalName(source, attachment);
      if (attachment.isVideo) {
        await PhotoManager.editor.saveVideo(
          galleryFile,
          title: _safeFileName(attachment),
        );
      } else {
        await PhotoManager.editor.saveImageWithPath(
          galleryFile.path,
          title: _safeFileName(attachment),
        );
      }
      return ChatSaveResult.saved;
    }

    final path = await FilePicker.saveFile(
      dialogTitle: 'Save ${_safeFileName(attachment)}',
      fileName: _safeFileName(attachment),
      type: FileType.any,
      bytes: await source.readAsBytes(),
    );
    return path == null ? ChatSaveResult.cancelled : ChatSaveResult.saved;
  }

  @visibleForTesting
  static ChatSaveDestination destinationFor({
    required MessageAttachment attachment,
    required bool isMobile,
  }) {
    return isMobile && attachment.isMedia
        ? ChatSaveDestination.gallery
        : ChatSaveDestination.locationPicker;
  }

  Future<void> _restore(ChatDownloadEntry entry) async {
    final attachment = entry.attachment;
    if (!attachment.isNetworkContent) {
      final file = File(_localPath(attachment.contentUrl!));
      final exists = await file.exists();
      entry._update(
        status: exists ? ChatDownloadStatus.cached : ChatDownloadStatus.failed,
        file: exists ? file : null,
        clearFile: !exists,
        error: exists ? null : StateError('The local file is unavailable.'),
        clearProgress: true,
      );
      return;
    }

    final cached = await _cacheManager.getFileFromCache(attachment.contentUrl!);
    entry._update(
      status: cached == null
          ? ChatDownloadStatus.idle
          : ChatDownloadStatus.cached,
      file: cached?.file,
      clearFile: cached == null,
      clearProgress: true,
      clearError: true,
    );
  }

  Future<File> _download(ChatDownloadEntry entry) async {
    await entry.restoreOperation;
    if (entry.file != null && await entry.file!.exists()) return entry.file!;

    final attachment = entry.attachment;
    if (!attachment.isNetworkContent) {
      await _restore(entry);
      if (entry.file != null && await entry.file!.exists()) return entry.file!;
      throw entry.error ?? StateError('The local file is unavailable.');
    }

    entry._update(
      status: ChatDownloadStatus.downloading,
      clearProgress: true,
      clearError: true,
    );

    try {
      await for (final response in _cacheManager.getFileStream(
        attachment.contentUrl!,
        key: attachment.contentUrl!,
        withProgress: true,
      )) {
        if (response is DownloadProgress) {
          entry._update(
            status: ChatDownloadStatus.downloading,
            progress: response.progress,
          );
        } else if (response is FileInfo) {
          entry._update(
            status: ChatDownloadStatus.cached,
            file: response.file,
            clearProgress: true,
            clearError: true,
          );
          return response.file;
        }
      }
      throw StateError('The download finished without a file.');
    } catch (error) {
      entry._update(
        status: ChatDownloadStatus.failed,
        error: error,
        clearProgress: true,
      );
      rethrow;
    }
  }

  Future<File> _fileWithOriginalName(
    File source,
    MessageAttachment attachment,
  ) async {
    final name = _safeFileName(attachment);
    if (source.path.endsWith('/$name')) return source;

    final directory = await getTemporaryDirectory();
    final output = File('${directory.path}/chat-save-$name');
    return source.copy(output.path);
  }

  String _keyFor(MessageAttachment attachment) =>
      attachment.contentUrl?.trim().isNotEmpty == true
      ? attachment.contentUrl!.trim()
      : attachment.id;
}

String _safeFileName(MessageAttachment attachment) {
  final fallback = attachment.isVideo
      ? 'video.mp4'
      : attachment.isImage
      ? 'image.jpg'
      : 'document';
  final value = attachment.originalName.trim().isEmpty
      ? fallback
      : attachment.originalName.trim();
  return value.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
}

String _localPath(String value) {
  final uri = Uri.tryParse(value);
  return uri?.scheme == 'file' ? uri!.toFilePath() : value;
}
