import 'package:weight/models/machine_list_item.dart';
import 'package:weight/models/running_bin_output.dart';
import 'package:weight/models/fresh_bin_output.dart';

import 'package:weight/services/settings_service.dart';

class CalculatorEvaluator {
  /// The machine series list configured in global Settings (defaults to A1..M2)
  static List<String> get machineSeriesList {
    final list = SettingsService.instance.machines;
    return list.isNotEmpty
        ? list
        : const [
            'A1', 'A2', 'B1', 'B2', 'C1', 'C2', 'D1', 'D2',
            'E1', 'E2', 'F1', 'F2', 'G1', 'G2', 'H1', 'H2',
            'I1', 'I2', 'J1', 'J2', 'K1', 'K2', 'L1', 'L2',
            'M1', 'M2',
          ];
  }

  /// Shortcut '>' method: Returns the next machine series in the sequence.
  /// A1 -> A2 -> B1 -> B2 -> ... -> M1 -> M2 -> A1
  static String getNextMachineSeries(String current) {
    final clean = current.trim().toUpperCase();
    final index = machineSeriesList.indexOf(clean);
    if (index == -1 || index == machineSeriesList.length - 1) {
      return machineSeriesList[0];
    }
    return machineSeriesList[index + 1];
  }

  /// Returns true if all 26 supported machine series have saved records
  static bool areAllMachinesSaved(Set<String> savedSeries) {
    final upperSaved = savedSeries.map((s) => s.trim().toUpperCase()).toSet();
    return machineSeriesList.every((m) => upperSaved.contains(m));
  }

  /// Auto-advance helper: Returns the next UNSAVED machine series in sequence,
  /// starting after `current` and cycling through A1..M2.
  /// If all machines are saved or no unsaved machine exists, returns null.
  static String? getNextUnsavedMachineSeries(
      String current, Set<String> savedSeries) {
    final upperSaved = savedSeries.map((s) => s.trim().toUpperCase()).toSet();
    final clean = current.trim().toUpperCase();
    int currentIndex = machineSeriesList.indexOf(clean);
    if (currentIndex == -1) currentIndex = 0;

    for (int i = 1; i <= machineSeriesList.length; i++) {
      final nextIndex = (currentIndex + i) % machineSeriesList.length;
      final candidate = machineSeriesList[nextIndex];
      if (!upperSaved.contains(candidate)) {
        return candidate;
      }
    }
    return null;
  }

  /// Converted Average Weight = entered value / 100000
  /// Example: 166 -> 0.00166, 155 -> 0.00155
  static double convertAverageWeight(double rawWeight) {
    if (rawWeight <= 0) return 0.0;
    return rawWeight / 100000.0;
  }

  /// Evaluates an arithmetic expression string containing numbers and operators '+' or '_' (subtraction).
  /// Example: "5000 + 3000" -> 8000.0
  /// Example: "120 + 50" -> 170.0
  /// Example: "5000 _ 1000" -> 4000.0
  static double? evaluateExpression(String expr) {
    if (expr.trim().isEmpty) return null;

    try {
      final sanitized = expr.replaceAll('_', '-').replaceAll(' ', '');

      final List<double> numbers = [];
      final List<String> operators = [];

      StringBuffer numberBuffer = StringBuffer();

      for (int i = 0; i < sanitized.length; i++) {
        final char = sanitized[i];

        if (char == '+' ||
            (char == '-' &&
                i > 0 &&
                sanitized[i - 1] != '+' &&
                sanitized[i - 1] != '-')) {
          if (numberBuffer.isNotEmpty) {
            numbers.add(double.parse(numberBuffer.toString()));
            numberBuffer.clear();
          }
          operators.add(char);
        } else {
          numberBuffer.write(char);
        }
      }

      if (numberBuffer.isNotEmpty) {
        numbers.add(double.parse(numberBuffer.toString()));
      }

      if (numbers.isEmpty) return null;

      double result = numbers[0];
      for (int i = 0; i < operators.length && i + 1 < numbers.length; i++) {
        final op = operators[i];
        final nextNum = numbers[i + 1];

        if (op == '+') {
          result += nextNum;
        } else if (op == '-') {
          result -= nextNum;
        }
      }

      return result;
    } catch (e) {
      return null;
    }
  }

  // --- Running Bin Calculation Methods ---

  /// Total Good = (Good Weight - 0.1) / Converted Average Weight
  /// Total Good = (Good Weight - selectedGoodOption) / Converted Average Weight
  static double calculateTotalGood(
      double goodWeight, double convertedAvgWeight, [double selectedGoodOption = 0.1]) {
    if (convertedAvgWeight <= 0) return 0.0;
    final raw = (goodWeight - selectedGoodOption) / convertedAvgWeight;
    return double.parse(raw.toStringAsFixed(8));
  }

  /// Current Good = Total Good - Previous Good
  static double calculateCurrentGood(double totalGood, double previousGood) {
    return totalGood - previousGood;
  }

  /// Current Rejection = (Rejection Weight - Selected Option) / Converted Average Weight
  static double calculateCurrentRejection({
    required double rejectionWeight,
    required double selectedOption,
    required double convertedAvgWeight,
  }) {
    if (convertedAvgWeight <= 0) return 0.0;
    final raw = (rejectionWeight - selectedOption) / convertedAvgWeight;
    return double.parse(raw.toStringAsFixed(8));
  }

  /// Total Rejection = Current Rejection + Previous Rejection
  static double calculateTotalRejection(
      double currentRejection, double previousRejection) {
    return currentRejection + previousRejection;
  }

  /// Total Tested = Total Good + Total Rejection + Q.C Constant
  /// Sums component integer-truncated values to ensure display consistency (never adding unrounded fractions).
  static double calculateTotalTested(double totalGood, double totalRejection, [double? qcConst]) {
    final qc = qcConst ?? SettingsService.instance.qcConstant;
    return totalGood.truncateToDouble() +
        totalRejection.truncateToDouble() +
        qc;
  }

  /// Current Total = Current Good + Current Rejection + Q.C Constant
  /// Sums component integer-truncated values to ensure display consistency.
  static double calculateCurrentTotal(
      double currentGood, double currentRejection, [double? qcConst]) {
    final qc = qcConst ?? SettingsService.instance.qcConstant;
    return currentGood.truncateToDouble() +
        currentRejection.truncateToDouble() +
        qc;
  }

  /// Executes complete Running Bin calculations given a saved List machine record
  static RunningBinOutput computeRunningBinOutput({
    required MachineListItem listRecord,
    required double goodWeight,
    required double rejectionWeight,
    required double selectedOption,
    double selectedGoodOption = 0.1,
  }) {
    final convertedAvg = listRecord.convertedAvgWeight;

    final totalGood = calculateTotalGood(goodWeight, convertedAvg, selectedGoodOption);
    final currentGood =
        calculateCurrentGood(totalGood, listRecord.previousGood);
    final currentRejection = calculateCurrentRejection(
      rejectionWeight: rejectionWeight,
      selectedOption: selectedOption,
      convertedAvgWeight: convertedAvg,
    );
    final totalRejection =
        calculateTotalRejection(currentRejection, listRecord.previousRejection);
    final totalTested = calculateTotalTested(totalGood, totalRejection);
    final currentTotal = calculateCurrentTotal(currentGood, currentRejection);

    return RunningBinOutput(
      machineSeries: listRecord.machineSeries,
      rawAvgWeight: listRecord.rawAvgWeight,
      convertedAvgWeight: convertedAvg,
      previousGood: listRecord.previousGood,
      previousRejection: listRecord.previousRejection,
      goodWeight: goodWeight,
      rejectionWeight: rejectionWeight,
      selectedOption: selectedOption,
      totalGood: totalGood,
      currentGood: currentGood,
      currentRejection: currentRejection,
      totalRejection: totalRejection,
      totalTested: totalTested,
      currentTotal: currentTotal,
    );
  }

  // --- Fresh Bin Calculation Methods ---

  /// Q.C Result = Entered Q.C * Q.C Constant
  static double calculateQcResult(double enteredQc, [double? qcConst]) {
    if (enteredQc <= 0) return 0.0;
    final qc = qcConst ?? SettingsService.instance.qcConstant;
    return enteredQc * qc;
  }

  /// Fresh Total Rejection = (Rejection Weight - Selected Option) / Converted Average Weight
  static double calculateFreshTotalRejection({
    required double rejectionWeight,
    required double selectedOption,
    required double convertedAvgWeight,
  }) {
    if (convertedAvgWeight <= 0) return 0.0;
    return (rejectionWeight - selectedOption) / convertedAvgWeight;
  }

  /// Fresh Total Tested = Total Good + Total Rejection + Q.C Result (where Q.C Result = Entered Q.C * 95)
  /// Sums component integer-truncated values to ensure display consistency (e.g. 2 + 2 + 0 = 4, never 5).
  static double calculateFreshTotalTested({
    required double totalGood,
    required double totalRejection,
    required double qcResult,
  }) {
    return totalGood.truncateToDouble() +
        totalRejection.truncateToDouble() +
        qcResult.truncateToDouble();
  }

  /// Executes complete Fresh Bin calculations
  static FreshBinOutput computeFreshBinOutput({
    required double rawAvgWeight,
    required double goodWeight,
    required double rejectionWeight,
    required double enteredQc,
    required double selectedOption,
    double selectedGoodOption = 0.1,
  }) {
    final convertedAvg = convertAverageWeight(rawAvgWeight);

    final totalGood = calculateTotalGood(goodWeight, convertedAvg, selectedGoodOption);
    final totalRejection = calculateFreshTotalRejection(
      rejectionWeight: rejectionWeight,
      selectedOption: selectedOption,
      convertedAvgWeight: convertedAvg,
    );
    final qcResult = calculateQcResult(enteredQc);
    final totalTested = calculateFreshTotalTested(
      totalGood: totalGood,
      totalRejection: totalRejection,
      qcResult: qcResult,
    );

    return FreshBinOutput(
      rawAvgWeight: rawAvgWeight,
      convertedAvgWeight: convertedAvg,
      goodWeight: goodWeight,
      rejectionWeight: rejectionWeight,
      enteredQc: enteredQc,
      qcResult: qcResult,
      selectedOption: selectedOption,
      totalGood: totalGood,
      totalRejection: totalRejection,
      totalTested: totalTested,
    );
  }
}
