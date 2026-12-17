import 'dart:convert';
import 'weight_storage_engine.dart';

class TemporaryStateService {
  static const String _keyListTempState = 'temp_list_input_state';
  static const String _keyRunningTempState = 'temp_running_input_state';
  static const String _keyFreshTempState = 'temp_fresh_input_state';

  // --- LIST TEMPORARY STATE ---
  static Future<void> saveListTempState({
    required String selectedMachine,
    required String avgWeight,
    required String prevGood,
    required String prevRej,
    required String activeField,
    required bool hasTemporaryInput,
  }) async {
    final storage = WeightStorageEngine.instance;
    if (!hasTemporaryInput) {
      await storage.remove(_keyListTempState);
      return;
    }

    final data = {
      'selectedMachine': selectedMachine,
      'avgWeight': avgWeight,
      'prevGood': prevGood,
      'prevRej': prevRej,
      'activeField': activeField,
      'hasTemporaryInput': true,
    };
    await storage.setString(_keyListTempState, jsonEncode(data));
  }

  static Future<Map<String, dynamic>?> getListTempState() async {
    final storage = WeightStorageEngine.instance;
    final jsonStr = await storage.getString(_keyListTempState);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearListTempState() async {
    final storage = WeightStorageEngine.instance;
    await storage.remove(_keyListTempState);
  }

  // --- RUNNING TEMPORARY STATE ---
  static Future<void> saveRunningTempState({
    required String selectedMachine,
    required String goodWeight,
    required String rejWeight,
    required double rejectionOption,
    required String activeField,
    required bool hasTemporaryInput,
  }) async {
    final storage = WeightStorageEngine.instance;
    if (!hasTemporaryInput) {
      await storage.remove(_keyRunningTempState);
      return;
    }

    final data = {
      'selectedMachine': selectedMachine,
      'goodWeight': goodWeight,
      'rejWeight': rejWeight,
      'rejectionOption': rejectionOption,
      'activeField': activeField,
      'hasTemporaryInput': true,
    };
    await storage.setString(_keyRunningTempState, jsonEncode(data));
  }

  static Future<Map<String, dynamic>?> getRunningTempState() async {
    final storage = WeightStorageEngine.instance;
    final jsonStr = await storage.getString(_keyRunningTempState);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearRunningTempState() async {
    final storage = WeightStorageEngine.instance;
    await storage.remove(_keyRunningTempState);
  }

  // --- FRESH TEMPORARY STATE ---
  static Future<void> saveFreshTempState({
    required String avgWeight,
    required String goodWeight,
    required String rejWeight,
    required String qc,
    required double rejectionOption,
    required String activeField,
    required bool hasTemporaryInput,
  }) async {
    final storage = WeightStorageEngine.instance;
    if (!hasTemporaryInput) {
      await storage.remove(_keyFreshTempState);
      return;
    }

    final data = {
      'avgWeight': avgWeight,
      'goodWeight': goodWeight,
      'rejWeight': rejWeight,
      'qc': qc,
      'rejectionOption': rejectionOption,
      'activeField': activeField,
      'hasTemporaryInput': true,
    };
    await storage.setString(_keyFreshTempState, jsonEncode(data));
  }

  static Future<Map<String, dynamic>?> getFreshTempState() async {
    final storage = WeightStorageEngine.instance;
    final jsonStr = await storage.getString(_keyFreshTempState);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearFreshTempState() async {
    final storage = WeightStorageEngine.instance;
    await storage.remove(_keyFreshTempState);
  }
}
