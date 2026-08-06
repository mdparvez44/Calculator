import '../utils/constants.dart';

/// Service for generating formatted WhatsApp report messages.
class WhatsAppReportService {
  /// Generates a WhatsApp-formatted report message based on report data, shift choice, and rework inputs.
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

    // 1. Date Header (*DD/MM/YY*)
    String day = date.day.toString().padLeft(2, '0');
    String month = date.month.toString().padLeft(2, '0');
    String year = (date.year % 100).toString().padLeft(2, '0');
    buffer.writeln("*$day/$month/$year*");
    buffer.writeln();

    // 2. Total Tested Qty in <Shift> shift is= ... & Overall Rejection %
    buffer.writeln("ET total tested Qty in $shiftName shift is= ${formatTruncated2(totalTestedGross)}grs");
    buffer.writeln();
    buffer.writeln("Rejection%= ${formatTruncated2(overallRejectPercentage)}%");
    buffer.writeln();

    // 3. Product-wise Rejection %
    for (var item in productData) {
      String productCode = item["productCode"].toString();
      double tested = (item["testedGross"] as num).toDouble();
      double reject = (item["rejectGross"] as num).toDouble();
      double percentage = tested == 0 ? 0.0 : truncateTo2((reject / tested) * 100);

      buffer.writeln("$productCode= ${formatTruncated2(percentage)}%");
      buffer.writeln();
    }

    // 4. Plant-wise Rejection % Details
    if (plantData.isNotEmpty) {
      buffer.writeln("*ET rejection% details (plant wise )*");
      buffer.writeln();
      for (var item in plantData) {
        String plant = item["plant"].toString();
        String productCode = item["productCode"].toString();
        double tested = truncateTo2(((item["totalTested"] ?? 0) as num).toDouble() / 144);
        double reject = truncateTo2(((item["totalReject"] ?? 0) as num).toDouble() / 144);
        double percentage = tested == 0 ? 0.0 : truncateTo2((reject / tested) * 100);

        buffer.writeln("$plant=${formatTruncated2(percentage)}%($productCode)");
        buffer.writeln();
      }
    }

    // 5. Rework Input (optional)
    if (reworkInput != null && reworkInput.trim().isNotEmpty) {
      buffer.writeln("*Rework*");
      buffer.writeln();
      buffer.writeln(reworkInput.trim());
    }

    return buffer.toString().trimRight();
  }
}
