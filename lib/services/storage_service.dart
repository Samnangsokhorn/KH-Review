import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  final _preferences = SharedPreferencesAsync();

  Future<StorageService> initialize() async {
    return this;
  }

  Future<void> setString(String key, String value) async {
    await _preferences.setString(key, value);
  }

  Future<bool> getBool(String key) async {
    return await _preferences.getBool(key) ?? false;
  }

  Future<void> setBool(String key, bool value) async {
    await _preferences.setBool(key, value);
  }

  Future<String> getString(String key) async {
    return await _preferences.getString(key) ?? '';
  }

  Future<List<String>> getStringList(String key) async {
    return await _preferences.getStringList(key) ?? [];
  }

  Future<void> setStringList(String key, List<String> value) async {
    await _preferences.setStringList(key, value);
  }

  Future<void> remove(String key) async {
    await _preferences.remove(key);
  }

  Future<void> clearAllStorage() async {
    await _preferences.clear();
  }
}
