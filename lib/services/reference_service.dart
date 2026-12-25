import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ReferenceModel {
  String? id;
  String? name;
  String? model;
  String? systemName;
  String? systemVersion;
  String? appVersion;

  ReferenceModel({
    this.id,
    this.name,
    this.model,
    this.systemName,
    this.systemVersion,
    this.appVersion,
  });

  factory ReferenceModel.fromMap(Map<String, dynamic> map) {
    return ReferenceModel(
      id: map['id']?.toString(),
      name: map['name']?.toString(),
      model: map['model']?.toString(),
      systemName: map['systemName']?.toString(),
      systemVersion: map['systemVersion']?.toString(),
      appVersion: map['appVersion']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'model': model,
      'systemName': systemName,
      'systemVersion': systemVersion,
      'appVersion': appVersion,
    };
  }
}

class ReferenceService {
  static final ReferenceService _instance = ReferenceService._internal();
  static ReferenceService get instance => _instance;
  ReferenceService._internal();

  late ReferenceModel reference;

  final _deviceInfo = DeviceInfoPlugin();

  Future<void> initialize() async {
    PackageInfo? appInfo;
    try {
      appInfo = await PackageInfo.fromPlatform();
    } catch (_) {
    } finally {
      try {
        if (Platform.isAndroid) {
          final androidInfo = await _deviceInfo.androidInfo;
          reference = ReferenceModel()
            ..id = androidInfo.id
            ..name = androidInfo.device
            ..model = androidInfo.model
            ..systemName = androidInfo.name
            ..systemVersion = androidInfo.version.release
            ..appVersion = appInfo?.version;
        } else if (Platform.isIOS) {
          final iosInfo = await _deviceInfo.iosInfo;
          reference = ReferenceModel()
            ..id = iosInfo.identifierForVendor
            ..name = iosInfo.modelName
            ..model = iosInfo.model
            ..systemName = iosInfo.systemName
            ..systemVersion = iosInfo.systemVersion
            ..appVersion = appInfo?.version;
        }
      } catch (e) {
        reference = ReferenceModel()
          ..id = null
          ..name = null
          ..model = null
          ..systemName = null
          ..systemVersion = null
          ..appVersion = null;
      }
    }
  }
}
