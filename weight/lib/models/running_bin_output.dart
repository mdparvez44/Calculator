class RunningBinOutput {
  final String machineSeries;
  final double rawAvgWeight;
  final double convertedAvgWeight;
  final double previousGood;
  final double previousRejection;
  final double goodWeight;
  final double rejectionWeight;
  final double selectedOption;
  final double totalGood;
  final double currentGood;
  final double currentRejection;
  final double totalRejection;
  final double totalTested;
  final double currentTotal;

  const RunningBinOutput({
    required this.machineSeries,
    required this.rawAvgWeight,
    required this.convertedAvgWeight,
    required this.previousGood,
    required this.previousRejection,
    required this.goodWeight,
    required this.rejectionWeight,
    required this.selectedOption,
    required this.totalGood,
    required this.currentGood,
    required this.currentRejection,
    required this.totalRejection,
    required this.totalTested,
    required this.currentTotal,
  });
}
