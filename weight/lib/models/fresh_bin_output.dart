class FreshBinOutput {
  final double rawAvgWeight;
  final double convertedAvgWeight;
  final double goodWeight;
  final double rejectionWeight;
  final double enteredQc;
  final double qcResult;
  final double selectedOption;
  final double totalGood;
  final double totalRejection;
  final double totalTested;

  const FreshBinOutput({
    required this.rawAvgWeight,
    required this.convertedAvgWeight,
    required this.goodWeight,
    required this.rejectionWeight,
    required this.enteredQc,
    required this.qcResult,
    required this.selectedOption,
    required this.totalGood,
    required this.totalRejection,
    required this.totalTested,
  });
}
