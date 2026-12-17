import 'package:flutter/material.dart';

import '../database/database.dart';
import '../models/production.dart';
import '../services/settings_service.dart';
import '../utils/constants.dart';

class ProductionProvider extends ChangeNotifier {
  String _machine = "";
  String _plant = "";
  String _productCode = "";

  String get machine {
    final list = SettingsService.instance.machines;
    if (list.isEmpty) return _machine;
    if (_machine.isEmpty || !list.contains(_machine)) {
      _machine = list.first;
    }
    return _machine;
  }

  set machine(String val) {
    _machine = val;
  }

  String get plant {
    final list = SettingsService.instance.plants;
    if (list.isEmpty) return _plant;
    if (_plant.isEmpty || !list.contains(_plant)) {
      _plant = list.first;
    }
    return _plant;
  }

  set plant(String val) {
    _plant = val;
  }

  String get productCode {
    final list = SettingsService.instance.productCodes;
    if (list.isEmpty) return _productCode;
    if (_productCode.isEmpty || !list.contains(_productCode)) {
      _productCode = list.first;
    }
    return _productCode;
  }

  set productCode(String val) {
    _productCode = val;
  }

  String good = "";
  String reject = "";
  String qa = "";
  String sample = "";

  int currentField = 0;
  int previousTotal = 0;

  ProductionProvider() {
    loadPreviousTotal();
  }

  int get currentTotal {
    final int g = int.tryParse(good) ?? 0;
    final int r = int.tryParse(reject) ?? 0;
    final int qInput = int.tryParse(qa) ?? 0;
    final double qcConst = SettingsService.instance.qcConstant;
    final int q = (qInput * qcConst).round();
    final int s = int.tryParse(sample) ?? 0;
    return g + r + q + s;
  }

  Future<void> loadPreviousTotal() async {
    try {
      final lastRecord = await DatabaseHelper.instance.getLastProduction();
      previousTotal = lastRecord?.tested ?? 0;
      if (hasListeners) {
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error loading previous total: $e");
    }
  }

  void selectField(int index) {
    if (index >= 0 && index <= 3) {
      currentField = index;
      notifyListeners();
    }
  }

  // ================= Number Pad =================

  void addNumber(String value) {
    switch (currentField) {
      case 0:
        good += value;
        break;
      case 1:
        reject += value;
        break;
      case 2:
        qa += value;
        break;
      case 3:
        sample += value;
        break;
    }

    notifyListeners();
  }

  void deleteOne() {
    switch (currentField) {
      case 0:
        if (good.isNotEmpty) {
          good = good.substring(0, good.length - 1);
        }
        break;

      case 1:
        if (reject.isNotEmpty) {
          reject = reject.substring(0, reject.length - 1);
        }
        break;

      case 2:
        if (qa.isNotEmpty) {
          qa = qa.substring(0, qa.length - 1);
        }
        break;

      case 3:
        if (sample.isNotEmpty) {
          sample = sample.substring(0, sample.length - 1);
        }
        break;
    }

    notifyListeners();
  }

  void clearCurrent() {
    switch (currentField) {
      case 0:
        good = "";
        break;
      case 1:
        reject = "";
        break;
      case 2:
        qa = "";
        break;
      case 3:
        sample = "";
        break;
    }

    notifyListeners();
  }

  void clearAll() {
    good = "";
    reject = "";
    qa = "";
    sample = "";
    currentField = 0;

    notifyListeners();
  }

  Future<bool> nextField() async {
    if (currentField < 3) {
      currentField++;
      notifyListeners();
      return false;
    }

    try {
      await saveCurrentRecord();
      debugPrint("Record saved successfully");
      clearAll();
      return true;
    } catch (e, s) {
      debugPrint("Save failed: $e");
      debugPrintStack(stackTrace: s);
      return false;
    }
  }

  // ================= Dropdowns =================

  void changeMachine(String value) {
    machine = value;
    notifyListeners();
  }

  void changePlant(String value) {
    plant = value;
    notifyListeners();
  }

  void changeProduct(String value) {
    productCode = value;
    notifyListeners();
  }

  // ================= Next Machine Button =================

  void nextMachine() {
    int index = machines.indexOf(machine);

    if (index == -1) {
      machine = machines.first;
    } else if (index < machines.length - 1) {
      machine = machines[index + 1];
    } else {
      machine = machines.first;
    }

    notifyListeners();
  }

  // ================= Save & Update Data =================
  Future<void> saveCurrentRecord() async {
    try {
      final int goodValue = int.tryParse(good) ?? 0;
      final int rejectValue = int.tryParse(reject) ?? 0;
      final int qaInput = int.tryParse(qa) ?? 0;
      final double qcConst = SettingsService.instance.qcConstant;
      final int qaValue = (qaInput * qcConst).round();
      final int sampleValue = int.tryParse(sample) ?? 0;

      final production = Production(
        machine: machine,
        plant: plant,
        productCode: productCode,
        good: goodValue,
        reject: rejectValue,
        qa: qaValue,
        sample: sampleValue,
        tested: goodValue + rejectValue + qaValue + sampleValue,
      );

      final id = await DatabaseHelper.instance.insertProduction(production);

      debugPrint("Saved record id = $id");
      await loadPreviousTotal();
    } catch (e, s) {
      debugPrint("SAVE ERROR: $e");
      debugPrintStack(stackTrace: s);
    }
  }

  Future<void> updateProductionRecord(Production production) async {
    try {
      debugPrint("Updating production record in DB: ${production.toMap()}");
      final count = await DatabaseHelper.instance.updateProduction(production);
      debugPrint("Updated records count = $count");
      notifyListeners();
    } catch (e, s) {
      debugPrint("UPDATE ERROR: $e");
      debugPrintStack(stackTrace: s);
    }
  }
}
