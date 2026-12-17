class RunningBinResult {
  final String machineNo;
  final double averageWeight;
  final double convertedAverageWeight;
  final double previousGood;
  final double previousRejection;
  final double goodWeight;
  final double rejectionWeight;
  final double selectedSubtraction;
  final double currentGood;
  final double currentRejection;
  final double totalGood;
  final double totalRejection;
  final double totalTested;

  const RunningBinResult({
    required this.machineNo,
    required this.averageWeight,
    required this.convertedAverageWeight,
    required this.previousGood,
    required this.previousRejection,
    required this.goodWeight,
    required this.rejectionWeight,
    required this.selectedSubtraction,
    required this.currentGood,
    required this.currentRejection,
    required this.totalGood,
    required this.totalRejection,
    required this.totalTested,
  });
}

class FreshBinResult {
  final String machineNo;
  final double averageWeight;
  final double convertedAverageWeight;
  final double goodWeight;
  final double rejectionWeight;
  final double goodPieces;
  final double rejectionPieces;
  final double totalTested;

  const FreshBinResult({
    required this.machineNo,
    required this.averageWeight,
    required this.convertedAverageWeight,
    required this.goodWeight,
    required this.rejectionWeight,
    required this.goodPieces,
    required this.rejectionPieces,
    required this.totalTested,
  });
}
