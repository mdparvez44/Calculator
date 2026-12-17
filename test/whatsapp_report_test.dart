import 'package:flutter_test/flutter_test.dart';
import 'package:et/services/whatsapp_report_service.dart';
import 'package:et/utils/constants.dart';

void main() {
  test('WhatsAppReportService generates message with correct format', () {
    final date = DateTime(2026, 8, 3);
    const double totalTestedGross = 2051.99;
    const double overallRejectPercentage = 7.17;

    final productData = [
      {"productCode": "N53RM", "testedGross": 100.0, "rejectGross": 8.64},
      {"productCode": "R53DRM", "testedGross": 100.0, "rejectGross": 8.81},
      {"productCode": "(TTK) N53PM", "testedGross": 100.0, "rejectGross": 5.20},
      {"productCode": "N49PM", "testedGross": 100.0, "rejectGross": 8.89},
    ];

    final plantData = [
      {
        "plant": "A",
        "productCode": "N53RM",
        "totalTested": 14400,
        "totalReject": 1070
      },
      {
        "plant": "B",
        "productCode": "N53RM",
        "totalTested": 14400,
        "totalReject": 1760
      },
      {
        "plant": "C",
        "productCode": "N53RM",
        "totalTested": 14400,
        "totalReject": 1628
      },
      {
        "plant": "E",
        "productCode": "N49PM",
        "totalTested": 14400,
        "totalReject": 1814
      },
      {
        "plant": "F",
        "productCode": "N49PM",
        "totalTested": 14400,
        "totalReject": 704
      },
      {
        "plant": "G",
        "productCode": "R53DRM",
        "totalTested": 14400,
        "totalReject": 1268
      },
    ];

    String result = WhatsAppReportService.generateReportMessage(
      date: date,
      shiftName: "First",
      totalTestedGross: totalTestedGross,
      overallRejectPercentage: overallRejectPercentage,
      productData: productData,
      plantData: plantData,
      reworkInput: "M1-leak on BT\nM2-seal issue",
    );

    expect(result, contains("*03/08/26*"));
    expect(
        result,
        contains(
            "ET total tested Qty in First shift is= ${formatTruncated2(totalTestedGross)}grs"));
    expect(result,
        contains("Rejection%= ${formatTruncated2(overallRejectPercentage)}%"));
    expect(result, contains("N53RM= 8.64%"));
    expect(result, contains("(TTK) N53PM= 5.20%"));
    expect(result, contains("*ET rejection% details (plant wise )*"));
    expect(result, contains("A=7.43%(N53RM)"));
    expect(result, isNot(contains("*First*")));
    expect(result, isNot(contains("*Second*")));
    expect(result, isNot(contains("*Third*")));
    expect(result, contains("*Rework*"));
    expect(result, contains("M1-leak on BT\nM2-seal issue"));
  });
}
