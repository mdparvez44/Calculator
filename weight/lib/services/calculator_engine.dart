import 'package:weight/models/machine_data.dart';
import 'package:weight/models/calculation_result.dart';
import 'package:weight/services/settings_service.dart';

class CalculatorEngine {
  /// 4. Average Weight Conversion: divides 3-digit average weight by 100000.
  /// Example: 166 -> 0.00166, 155 -> 0.00155, 162 -> 0.00162, 170 -> 0.00170
  static double convertAverageWeight(double avgWeight) {
    if (avgWeight <= 0) return 0.0;
    return avgWeight / 100000.0;
  }

  /// 6. Total Good: (Good Weight - goodOption) / Converted Average Weight
  static double calculateTotalGood(
      double goodWeight, double convertedAvgWeight, [double goodOption = 0.1]) {
    if (convertedAvgWeight <= 0) return 0.0;
    return (goodWeight - goodOption) / convertedAvgWeight;
  }

  /// 7. Current Good: Total Good - Previous Good
  static double calculateCurrentGood(double totalGood, double previousGood) {
    return totalGood - previousGood;
  }

  /// 9. Current Rejection: (Rejection Weight - Selected Subtraction Option) / Converted Average Weight
  static double calculateCurrentRejection({
    required double rejectionWeight,
    required double subtractionValue,
    required double convertedAvgWeight,
  }) {
    if (convertedAvgWeight <= 0) return 0.0;
    return (rejectionWeight - subtractionValue) / convertedAvgWeight;
  }

  /// 10. Total Rejection: Previous Rejection + Current Rejection
  static double calculateTotalRejection(
      double previousRejection, double currentRejection) {
    return previousRejection + currentRejection;
  }

  /// 11. Total Tested: Total Good + Total Rejection + Q.C Constant
  static double calculateTotalTested(double totalGood, double totalRejection, [double? qcConst]) {
    final qc = qcConst ?? SettingsService.instance.qcConstant;
    return totalGood.truncateToDouble() +
        totalRejection.truncateToDouble() +
        qc;
  }

  /// Full Running Bin Calculation execution
  static RunningBinResult computeRunningBin({
    required MachineData savedMachine,
    required double goodWeight,
    required double rejectionWeight,
    required double subtractionValue,
  }) {
    final convertedAvgWeight = savedMachine.convertedAverageWeight;

    // Total Good = (Good Weight - 0.1) / Converted Average Weight
    final totalGood = calculateTotalGood(goodWeight, convertedAvgWeight);

    // Current Good = Total Good - Previous Good
    final currentGood =
        calculateCurrentGood(totalGood, savedMachine.previousGood);

    // Current Rejection = (Rejection Weight - Subtraction Value) / Converted Average Weight
    final currentRejection = calculateCurrentRejection(
      rejectionWeight: rejectionWeight,
      subtractionValue: subtractionValue,
      convertedAvgWeight: convertedAvgWeight,
    );

    // Total Rejection = Previous Rejection + Current Rejection
    final totalRejection = calculateTotalRejection(
        savedMachine.previousRejection, currentRejection);

    // Total Tested = Total Good + Total Rejection + 95
    final totalTested = calculateTotalTested(totalGood, totalRejection);

    return RunningBinResult(
      machineNo: savedMachine.machineNo,
      averageWeight: savedMachine.averageWeight,
      convertedAverageWeight: convertedAvgWeight,
      previousGood: savedMachine.previousGood,
      previousRejection: savedMachine.previousRejection,
      goodWeight: goodWeight,
      rejectionWeight: rejectionWeight,
      selectedSubtraction: subtractionValue,
      currentGood: currentGood,
      currentRejection: currentRejection,
      totalGood: totalGood,
      totalRejection: totalRejection,
      totalTested: totalTested,
    );
  }

  /// Full Fresh Bin Calculation execution
  static FreshBinResult computeFreshBin({
    required String machineNo,
    required double averageWeight,
    required double goodWeight,
    required double rejectionWeight,
  }) {
    final convertedAvgWeight = convertAverageWeight(averageWeight);
    final goodPieces = calculateTotalGood(goodWeight, convertedAvgWeight);
    final rejectionPieces =
        rejectionWeight / (convertedAvgWeight > 0 ? convertedAvgWeight : 1.0);
    final totalTested = goodPieces + rejectionPieces;

    return FreshBinResult(
      machineNo: machineNo.trim().toUpperCase(),
      averageWeight: averageWeight,
      convertedAverageWeight: convertedAvgWeight,
      goodWeight: goodWeight,
      rejectionWeight: rejectionWeight,
      goodPieces: goodPieces,
      rejectionPieces: rejectionPieces,
      totalTested: totalTested,
    );
  }
}
