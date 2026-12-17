import '../utils/constants.dart';

/// Service for generating formatted WhatsApp report messages.
class WhatsAppReportService {
  static String generateReportMessage({
    required DateTime date,
    required String shiftName,
    required double totalTestedGross,
    required double overallRejectPercentage,
    required List<Map<String, dynamic>> productData,
    required List<Map<String, dynamic>> plantData,
    String? reworkInput,
  }) {
    final StringBuffer buffer = StringBuffer();

    // Date
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = (date.year % 100).toString().padLeft(2, '0');

    buffer.writeln("*$day/$month/$year*");
    buffer.writeln();

    // Total tested and overall rejection
    buffer.writeln(
      "ET total tested Qty in $shiftName shift is ${totalTestedGross.toInt()}grs",
    );

    buffer.writeln(
      "Rejection%= ${formatTruncated2(overallRejectPercentage)}%",
    );
    buffer.writeln();

    // Product-wise rejection percentages
    for (var item in productData) {
      final productCode = item["productCode"].toString();
      final tested = (item["testedGross"] as num).toDouble();
      final reject = (item["rejectGross"] as num).toDouble();

      final percentage =
          tested == 0 ? 0.0 : truncateTo2((reject / tested) * 100);

      buffer.writeln(
        "$productCode= ${formatTruncated2(percentage)}%",
      );
    }

    // Plant-wise rejection percentages
    if (plantData.isNotEmpty) {
      buffer.writeln();
      buffer.writeln("*ET rejection% details (plant wise )*");
      buffer.writeln();

      for (var item in plantData) {
        final plant = item["plant"].toString();
        final productCode = item["productCode"].toString();

        final tested = truncateTo2(
          ((item["totalTested"] ?? 0) as num).toDouble() / 144,
        );

        final reject = truncateTo2(
          ((item["totalReject"] ?? 0) as num).toDouble() / 144,
        );

        final percentage =
            tested == 0 ? 0.0 : truncateTo2((reject / tested) * 100);

        buffer.writeln(
          "$plant= ${formatTruncated2(percentage)}%($productCode)",
        );
        buffer.writeln();
      }
    }

    // Rework details
    if (reworkInput != null && reworkInput.trim().isNotEmpty) {
      buffer.writeln("*Rework*");
      buffer.writeln(reworkInput.trim());
    }

    return buffer.toString().trimRight();
  }
}
