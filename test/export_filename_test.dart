import 'package:flutter_test/flutter_test.dart';

String generateExportFileName(String shift, DateTime date) {
  String dateStr = "${date.day}-${date.month}-${date.year}";
  return "${shift}_$dateStr.xlsx";
}

void main() {
  test(
      'Export Filename Generator follows Shift_D-M-YYYY.xlsx format without leading zeros',
      () {
    // Single digit day and month: 3 August 2026
    DateTime date1 = DateTime(2026, 8, 3);
    expect(generateExportFileName("First", date1), "First_3-8-2026.xlsx");
    expect(generateExportFileName("Second", date1), "Second_3-8-2026.xlsx");
    expect(generateExportFileName("Night", date1), "Night_3-8-2026.xlsx");

    // Double digit day and month: 12 October 2026
    DateTime date2 = DateTime(2026, 10, 12);
    expect(generateExportFileName("First", date2), "First_12-10-2026.xlsx");
  });
}
