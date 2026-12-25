import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as p;
import 'package:travel_project/core/widgets/toast/app_toast.dart';

mixin ImageUtil {
  static Future<XFile?> pickImage(ImageSource source) async {
    final image = await ImagePicker().pickImage(source: source);
    return image;
  }

  static Future<List<XFile>> pickMultiImage() async {
    final image = await ImagePicker().pickMultiImage();
    return image;
  }

  static Future<File> uint8ListToFile(Uint8List data) async {
    final buffer = data.buffer;
    String tempPath = (await getTemporaryDirectory()).path;
    final filePath = '$tempPath/${DateTime.now().millisecondsSinceEpoch}.png';
    return File(
      filePath,
    ).writeAsBytes(buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  }

  static Future<Uint8List> fileToUint8List(File file) async {
    return await file.readAsBytes();
  }

  static Future<File?> compress(String path) async {
    try {
      final dir = await getTemporaryDirectory();
      final base = p.basenameWithoutExtension(path);

      final targetPath = p.join(dir.path, "${base}_compressed.jpg");
      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        path,
        targetPath,
        quality: 80,
      );
      if (compressedFile != null) return File(compressedFile.path);
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveImageToGallery(String url) async {
    void failToast() {
      AppToast.show('Failed to download photo.', type: .error);
    }

    void successToast() {
      AppToast.show('downloaded a photo to your gallery.');
    }

    try {
      if (!await Gal.hasPermission()) {
        if (!await Gal.requestPermission()) failToast();
      }

      final response = await Dio().get<List<int>>(
        url,
        options: Options(responseType: .bytes),
      );

      await Gal.putImageBytes(.fromList(response.data!));
      successToast();
    } on GalException catch (_) {
      failToast();
    } on DioException catch (_) {
      failToast();
    }
  }
}
