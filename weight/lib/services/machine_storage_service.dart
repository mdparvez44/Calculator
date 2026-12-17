import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:weight/models/machine_list_item.dart';
import 'weight_storage_engine.dart';

class MachineStorageService {
  static const String _storageKey = 'list_screen_machine_records_v2';

  /// Saves or updates a machine record locally on the device (keyed uniquely by machine series)
  static Future<MachineListItem> saveMachineRecord(MachineListItem item) async {
    final storage = WeightStorageEngine.instance;
    final all = await getAllSavedRecords();

    final key = item.machineSeries.trim().toUpperCase();
    all[key] = item;

    final Map<String, dynamic> encodedMap = {};
    all.forEach((k, v) {
      encodedMap[k] = v.toMap();
    });

    final success =
        await storage.setString(_storageKey, json.encode(encodedMap));
    if (!success) {
      debugPrint("MachineStorageService: Failed to save record for key $key");
    }
    return item;
  }

  /// Checks if a record exists for a specific machine series (e.g. "A1")
  static Future<bool> hasRecordForMachine(String machineSeries) async {
    if (machineSeries.trim().isEmpty) return false;
    final all = await getAllSavedRecords();
    return all.containsKey(machineSeries.trim().toUpperCase());
  }

  /// Gets saved record for a specific machine series (e.g., "A1")
  static Future<MachineListItem?> getRecordForMachine(
      String machineSeries) async {
    if (machineSeries.trim().isEmpty) return null;
    final all = await getAllSavedRecords();
    return all[machineSeries.trim().toUpperCase()];
  }

  /// Retrieves all saved machine records
  static Future<Map<String, MachineListItem>> getAllSavedRecords() async {
    try {
      final storage = WeightStorageEngine.instance;
      final raw = await storage.getString(_storageKey);
      if (raw == null || raw.isEmpty) return {};

      final Map<String, dynamic> decodedJson = json.decode(raw);
      final Map<String, MachineListItem> result = {};

      decodedJson.forEach((key, value) {
        final upperKey = key.trim().toUpperCase();
        if (value is String) {
          result[upperKey] = MachineListItem.fromJson(value);
        } else if (value is Map) {
          result[upperKey] =
              MachineListItem.fromMap(Map<String, dynamic>.from(value));
        }
      });

      return result;
    } catch (e) {
      debugPrint("MachineStorageService error reading records: $e");
      return {};
    }
  }

  /// Deletes a record for a specific machine series
  static Future<void> deleteRecord(String machineSeries) async {
    final storage = WeightStorageEngine.instance;
    final all = await getAllSavedRecords();
    final key = machineSeries.trim().toUpperCase();

    if (all.containsKey(key)) {
      all.remove(key);
      final Map<String, dynamic> encodedMap = {};
      all.forEach((k, v) {
        encodedMap[k] = v.toMap();
      });
      await storage.setString(_storageKey, json.encode(encodedMap));
    }
  }
}
