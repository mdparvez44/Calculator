import 'dart:convert';

class MachineData {
  final String machineNo;
  final double averageWeight; // e.g. 166.0
  final double convertedAverageWeight; // e.g. 0.00166
  final double previousGood; // e.g. 5000.0
  final double previousRejection; // e.g. 120.0
  final DateTime savedAt;

  MachineData({
    required String machineNo,
    required this.averageWeight,
    required this.convertedAverageWeight,
    required this.previousGood,
    required this.previousRejection,
    DateTime? savedAt,
  })  : machineNo = machineNo.trim().toUpperCase(),
        savedAt = savedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'machineNo': machineNo,
      'averageWeight': averageWeight,
      'convertedAverageWeight': convertedAverageWeight,
      'previousGood': previousGood,
      'previousRejection': previousRejection,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  factory MachineData.fromMap(Map<String, dynamic> map) {
    return MachineData(
      machineNo: map['machineNo'] ?? '',
      averageWeight: (map['averageWeight'] as num).toDouble(),
      convertedAverageWeight: (map['convertedAverageWeight'] as num).toDouble(),
      previousGood: (map['previousGood'] as num).toDouble(),
      previousRejection: (map['previousRejection'] as num).toDouble(),
      savedAt: map['savedAt'] != null
          ? DateTime.tryParse(map['savedAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory MachineData.fromJson(String source) =>
      MachineData.fromMap(json.decode(source));
}
