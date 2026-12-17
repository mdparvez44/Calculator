import 'dart:convert';

class MachineListItem {
  final String machineSeries;
  final double rawAvgWeight;
  final double convertedAvgWeight;
  final double previousGood;
  final double previousRejection;
  final DateTime updatedAt;

  MachineListItem({
    required String machineSeries,
    required this.rawAvgWeight,
    required this.convertedAvgWeight,
    required this.previousGood,
    required this.previousRejection,
    DateTime? updatedAt,
  })  : machineSeries = machineSeries.trim().toUpperCase(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'machineSeries': machineSeries,
      'rawAvgWeight': rawAvgWeight,
      'convertedAvgWeight': convertedAvgWeight,
      'previousGood': previousGood,
      'previousRejection': previousRejection,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MachineListItem.fromMap(Map<String, dynamic> map) {
    return MachineListItem(
      machineSeries: map['machineSeries'] ?? '',
      rawAvgWeight: (map['rawAvgWeight'] as num).toDouble(),
      convertedAvgWeight: (map['convertedAvgWeight'] as num).toDouble(),
      previousGood: (map['previousGood'] as num).toDouble(),
      previousRejection: (map['previousRejection'] as num).toDouble(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory MachineListItem.fromJson(String source) =>
      MachineListItem.fromMap(json.decode(source));
}
