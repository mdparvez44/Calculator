import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoodOption {
  final String value;
  final bool isEnabled;
  final bool isPermanent;

  GoodOption({
    required this.value,
    this.isEnabled = true,
    this.isPermanent = false,
  });

  Map<String, dynamic> toMap() => {
        'value': value,
        'isEnabled': isEnabled,
        'isPermanent': isPermanent,
      };

  factory GoodOption.fromMap(Map<String, dynamic> map) => GoodOption(
        value: map['value']?.toString() ?? '',
        isEnabled: map['isEnabled'] == true,
        isPermanent: map['isPermanent'] == true,
      );

  GoodOption copyWith({bool? isEnabled}) => GoodOption(
        value: value,
        isEnabled: isEnabled ?? this.isEnabled,
        isPermanent: isPermanent,
      );
}

class SettingsService extends ChangeNotifier {
  static SettingsService? _instance;

  SettingsService._();

  static SettingsService get instance {
    _instance ??= SettingsService._();
    return _instance!;
  }

  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  static const List<String> defaultMachines = [
    "A1", "A2", "B1", "B2", "C1", "C2", "D1", "D2",
    "E1", "E2", "F1", "F2", "G1", "G2", "H1", "H2",
    "I1", "I2", "J1", "J2", "K1", "K2", "L1", "L2",
    "M1", "M2",
  ];

  static const List<String> defaultPlants = ["TTK", "A", "B", "C", "D", "E", "F", "G"];

  static const List<String> defaultProductCodes = [
    "N53PM", "N53RM", "N40UM", "N56TCFM", "N56CFM", "R53DRM", "N58PM", "N58RM",
    "N53CM", "N53FCM", "NS3FCM", "N52FM", "N53FM", "N53THM", "N53TM", "N53DM",
    "N53CDM", "N53PCM", "Y53PM", "O53PM", "BULK", "190MM", "N49DSM", "N49ISM",
    "N49PM", "R53PM", "P53PM", "P53CM", "R53CM", "U49PM", "U53PM", "E49PM",
    "B53PM", "Y49PM",
  ];

  static const String _keyMachines = 'settings_machines_v1';
  static const String _keyProductCodes = 'settings_product_codes_v1';
  static const String _keyPlants = 'settings_plants_v1';
  static const String _keyGoodOptions = 'settings_good_options_v1';
  static const String _keyRejectionOptions = 'settings_rejection_options_v1';
  static const String _keyQcConstant = 'settings_qc_constant_v1';

  List<String> _machines = [];
  List<String> _productCodes = [];
  List<String> _plants = [];
  List<GoodOption> _goodOptions = [];
  List<String> _rejectionOptions = [];
  double _qcConstant = 95.0;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  List<String> get machines => List.unmodifiable(_machines);
  List<String> get productCodes => List.unmodifiable(_productCodes);
  List<String> get plants => List.unmodifiable(_plants);
  List<GoodOption> get goodOptions => List.unmodifiable(_goodOptions);
  List<String> get enabledGoodOptions => List.unmodifiable(
        _goodOptions.where((g) => g.isEnabled).map((g) => g.value),
      );
  List<String> get rejectionOptions => List.unmodifiable(_rejectionOptions);
  double get qcConstant => _qcConstant;

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();

    // Machines
    final rawMachines = prefs.getStringList(_keyMachines);
    if (rawMachines != null && rawMachines.isNotEmpty) {
      _machines = List.from(rawMachines);
    } else {
      _machines = List.from(defaultMachines);
      await prefs.setStringList(_keyMachines, _machines);
    }

    // Product Codes
    final rawProducts = prefs.getStringList(_keyProductCodes);
    if (rawProducts != null && rawProducts.isNotEmpty) {
      _productCodes = List.from(rawProducts);
    } else {
      _productCodes = List.from(defaultProductCodes);
      await prefs.setStringList(_keyProductCodes, _productCodes);
    }

    // Plants
    final rawPlants = prefs.getStringList(_keyPlants);
    if (rawPlants != null && rawPlants.isNotEmpty) {
      _plants = List.from(rawPlants);
    } else {
      _plants = List.from(defaultPlants);
      await prefs.setStringList(_keyPlants, _plants);
    }

    // Rejection Options
    final rawRejections = prefs.getStringList(_keyRejectionOptions);
    if (rawRejections != null && rawRejections.isNotEmpty) {
      _rejectionOptions = List.from(rawRejections);
      if (!_rejectionOptions.contains('CSTM')) {
        _rejectionOptions.add('CSTM');
      }
    } else {
      _rejectionOptions = ['0.21', '3', '3.4', 'CSTM'];
      await prefs.setStringList(_keyRejectionOptions, _rejectionOptions);
    }

    // Good Options
    final rawGood = prefs.getString(_keyGoodOptions);
    if (rawGood != null && rawGood.isNotEmpty) {
      try {
        final List decoded = json.decode(rawGood);
        _goodOptions = decoded.map((e) => GoodOption.fromMap(e)).toList();
      } catch (e) {
        _goodOptions = _defaultGoodOptions();
      }
    } else {
      _goodOptions = _defaultGoodOptions();
      await _saveGoodOptions(prefs);
    }
    if (!_goodOptions.any((g) => g.value.toUpperCase() == 'CSTM')) {
      _goodOptions.add(GoodOption(value: 'CSTM', isEnabled: true, isPermanent: true));
      await _saveGoodOptions(prefs);
    }

    // Q.C Constant
    final rawQc = prefs.getDouble(_keyQcConstant);
    if (rawQc != null && rawQc > 0) {
      _qcConstant = rawQc;
    } else {
      _qcConstant = 95.0;
      await prefs.setDouble(_keyQcConstant, _qcConstant);
    }

    _initialized = true;
    notifyListeners();
  }

  List<GoodOption> _defaultGoodOptions() => [
        GoodOption(value: '0.1', isEnabled: true, isPermanent: false),
        GoodOption(value: 'CSTM', isEnabled: true, isPermanent: true),
      ];

  Future<void> _saveGoodOptions(SharedPreferences prefs) async {
    final encoded = json.encode(_goodOptions.map((g) => g.toMap()).toList());
    await prefs.setString(_keyGoodOptions, encoded);
  }

  // --- Machine Operations ---
  Future<String?> addMachine(String name) async {
    final clean = name.trim().toUpperCase();
    if (clean.isEmpty) return 'Machine series cannot be empty';
    if (_machines.any((m) => m.toUpperCase() == clean)) {
      return 'Machine series "$clean" already exists';
    }
    _machines.add(clean);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyMachines, _machines);
    notifyListeners();
    return null;
  }

  Future<void> removeMachine(String name) async {
    final clean = name.trim().toUpperCase();
    _machines.removeWhere((m) => m.toUpperCase() == clean);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyMachines, _machines);
    notifyListeners();
  }

  // --- Product Code Operations ---
  Future<String?> addProductCode(String code) async {
    final clean = code.trim().toUpperCase();
    if (clean.isEmpty) return 'Product code cannot be empty';
    if (_productCodes.any((p) => p.toUpperCase() == clean)) {
      return 'Product code "$clean" already exists';
    }
    _productCodes.add(clean);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyProductCodes, _productCodes);
    notifyListeners();
    return null;
  }

  Future<void> removeProductCode(String code) async {
    final clean = code.trim().toUpperCase();
    _productCodes.removeWhere((p) => p.toUpperCase() == clean);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyProductCodes, _productCodes);
    notifyListeners();
  }

  // --- Plant Operations ---
  Future<String?> addPlant(String name) async {
    final clean = name.trim().toUpperCase();
    if (clean.isEmpty) return 'Plant name cannot be empty';
    if (_plants.any((p) => p.toUpperCase() == clean)) {
      return 'Plant "$clean" already exists';
    }
    _plants.add(clean);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyPlants, _plants);
    notifyListeners();
    return null;
  }

  Future<void> removePlant(String name) async {
    final clean = name.trim().toUpperCase();
    _plants.removeWhere((p) => p.toUpperCase() == clean);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyPlants, _plants);
    notifyListeners();
  }

  // --- Rejection Option Operations ---
  Future<String?> addRejectionOption(String option) async {
    final clean = option.trim().toUpperCase();
    if (clean.isEmpty) return 'Option value cannot be empty';
    if (clean != 'CSTM') {
      final parsed = double.tryParse(clean);
      if (parsed == null || parsed < 0) {
        return 'Please enter a valid numeric value';
      }
    }
    if (_rejectionOptions.any((r) => r.toUpperCase() == clean)) {
      return 'Rejection option "$clean" already exists';
    }

    final cstmIdx = _rejectionOptions.indexOf('CSTM');
    if (cstmIdx != -1) {
      _rejectionOptions.insert(cstmIdx, clean);
    } else {
      _rejectionOptions.add(clean);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyRejectionOptions, _rejectionOptions);
    notifyListeners();
    return null;
  }

  Future<void> removeRejectionOption(String option) async {
    final clean = option.trim().toUpperCase();
    if (clean == 'CSTM') return;
    _rejectionOptions.removeWhere((r) => r.toUpperCase() == clean);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyRejectionOptions, _rejectionOptions);
    notifyListeners();
  }

  // --- Good Option Operations ---
  Future<String?> addGoodOption(String option) async {
    final clean = option.trim().toUpperCase();
    if (clean.isEmpty) return 'Option value cannot be empty';
    if (clean != 'CSTM') {
      final parsed = double.tryParse(clean);
      if (parsed == null || parsed < 0) {
        return 'Please enter a valid numeric value';
      }
    }
    if (_goodOptions.any((g) => g.value.toUpperCase() == clean)) {
      return 'Good option "$clean" already exists';
    }

    final newOpt = GoodOption(
      value: clean,
      isEnabled: true,
      isPermanent: clean == 'CSTM',
    );

    final cstmIdx = _goodOptions.indexWhere((g) => g.value.toUpperCase() == 'CSTM');
    if (cstmIdx != -1) {
      _goodOptions.insert(cstmIdx, newOpt);
    } else {
      _goodOptions.add(newOpt);
    }

    final prefs = await SharedPreferences.getInstance();
    await _saveGoodOptions(prefs);
    notifyListeners();
    return null;
  }

  Future<void> toggleGoodOption(String option, bool enabled) async {
    final clean = option.trim().toUpperCase();
    final idx = _goodOptions.indexWhere((g) => g.value.toUpperCase() == clean);
    if (idx != -1) {
      _goodOptions[idx] = _goodOptions[idx].copyWith(isEnabled: enabled);
      final prefs = await SharedPreferences.getInstance();
      await _saveGoodOptions(prefs);
      notifyListeners();
    }
  }

  Future<void> removeGoodOption(String option) async {
    final clean = option.trim().toUpperCase();
    final opt = _goodOptions.firstWhere(
      (g) => g.value.toUpperCase() == clean,
      orElse: () => GoodOption(value: ''),
    );
    if (opt.value.isEmpty || opt.isPermanent) return;

    _goodOptions.removeWhere((g) => g.value.toUpperCase() == clean);
    final prefs = await SharedPreferences.getInstance();
    await _saveGoodOptions(prefs);
    notifyListeners();
  }

  // --- Q.C Constant Operations ---
  Future<String?> updateQcConstant(double val) async {
    if (val <= 0) return 'Q.C constant must be a positive numeric value';
    _qcConstant = val;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyQcConstant, _qcConstant);
    notifyListeners();
    return null;
  }
}
