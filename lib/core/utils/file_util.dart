import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:travel_project/core/widgets/toast/app_toast.dart';

class FileUtil {
  static Future<void> saveFile(String url) async {
    File? tempFile;

    try {
      tempFile = await _downloadFile(url);

      final savedPath = await FilePicker.saveFile(
        fileName: _fileNameFromUrl(url),
        bytes: await tempFile.readAsBytes(),
      );

      // null means the user cancelled the dialog, which isn't an error
      if (savedPath != null) {
        AppToast.show('Saved a file to device.');
      }
    } catch (e, stackTrace) {
      debugPrint('Failed to save file: $e\n$stackTrace');
      AppToast.show('Failed to download file.', type: .error);
    } finally {
      try {
        if (tempFile != null && await tempFile.exists()) {
          await tempFile.delete();
        }
      } on FileSystemException catch (e) {
        debugPrint('Failed to delete temp file: $e');
      }
    }
  }

  static Future<File> _downloadFile(String url) async {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/${DateTime.now().microsecondsSinceEpoch}';

    await Dio().download(
      url,
      path,
      onReceiveProgress: (received, total) {
        if (total > 0) {
          debugPrint('${(received / total * 100).toStringAsFixed(0)}%');
        }
      },
    );

    return File(path);
  }

  static String _fileNameFromUrl(String url) {
    final name = Uri.parse(
      url,
    ).pathSegments.where((segment) => segment.isNotEmpty).lastOrNull;

    return name?.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_') ??
        'download_${DateTime.now().millisecondsSinceEpoch}';
  }
}
