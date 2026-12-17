import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WeightStorageEngine {
  static WeightStorageEngine? _instance;

  WeightStorageEngine._();

  static WeightStorageEngine get instance {
    _instance ??= WeightStorageEngine._();
    return _instance!;
  }

  /// Explicitly reset in-memory instance (useful for unit testing setups)
  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<bool> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString(key, value);
  }

  Future<bool> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.remove(key);
  }

  Future<bool> clear() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.clear();
  }
}
