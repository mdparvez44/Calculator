import 'dart:convert';
import 'package:weight/models/machine_data.dart';
import 'weight_storage_engine.dart';

class StorageService {
  static const String _storageKey = 'running_bin_machines_v1';

  /// Saves or updates machine running bin baseline info locally on the phone
  static Future<MachineData> saveMachineData(MachineData data) async {
    final storage = WeightStorageEngine.instance;
    final all = await getAllSavedMachines();

    final key = data.machineNo.toUpperCase();
    all[key] = data;

    final Map<String, String> encodedMap = {};
    all.forEach((k, v) {
      encodedMap[k] = v.toJson();
    });

    await storage.setString(_storageKey, json.encode(encodedMap));
    return data;
  }

  /// Gets saved machine profile by machine number
  static Future<MachineData?> getSavedMachine(String machineNo) async {
    if (machineNo.trim().isEmpty) return null;
    final all = await getAllSavedMachines();
    return all[machineNo.trim().toUpperCase()];
  }

  /// Retrieves all saved machine baseline profiles from local storage
  static Future<Map<String, MachineData>> getAllSavedMachines() async {
    try {
      final storage = WeightStorageEngine.instance;
      final raw = await storage.getString(_storageKey);
      if (raw == null || raw.isEmpty) return {};

      final Map<String, dynamic> decodedJson = json.decode(raw);
      final Map<String, MachineData> result = {};

      decodedJson.forEach((key, value) {
        if (value is String) {
          result[key] = MachineData.fromJson(value);
        } else if (value is Map<String, dynamic>) {
          result[key] = MachineData.fromMap(value);
        }
      });

      return result;
    } catch (e) {
      return {};
    }
  }

  /// Deletes a machine baseline profile from local storage
  static Future<void> deleteSavedMachine(String machineNo) async {
    final storage = WeightStorageEngine.instance;
    final all = await getAllSavedMachines();
    final key = machineNo.trim().toUpperCase();

    if (all.containsKey(key)) {
      all.remove(key);
      final Map<String, String> encodedMap = {};
      all.forEach((k, v) {
        encodedMap[k] = v.toJson();
      });
      await storage.setString(_storageKey, json.encode(encodedMap));
    }
  }
}
