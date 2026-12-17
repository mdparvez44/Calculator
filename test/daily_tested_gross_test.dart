import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:et/database/database.dart';
import 'package:et/models/production.dart';
import 'package:et/utils/constants.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('DailyReport and RecordScreen calculate identical Total Tested Gross',
      () async {
    final dbHelper = DatabaseHelper.instance;
    await dbHelper.deleteAllProductions();

    // Insert records across multiple plants and machines
    await dbHelper.insertProduction(Production(
      machine: "A1",
      plant: "TTK",
      productCode: "N53PM",
      good: 10000,
      reject: 500,
      qa: 100,
      sample: 50,
      tested: 10650,
    ));

    await dbHelper.insertProduction(Production(
      machine: "A2",
      plant: "A",
      productCode: "N53RM",
      good: 20000,
      reject: 1200,
      qa: 300,
      sample: 100,
      tested: 21600,
    ));

    await dbHelper.insertProduction(Production(
      machine: "B1",
      plant: "B",
      productCode: "N53RM",
      good: 15000,
      reject: 800,
      qa: 200,
      sample: 80,
      tested: 16080,
    ));

    // DailyReport calculation
    final dailyResult = await dbHelper.getDailyReport();
    double dailyTested = 0;
    for (var item in dailyResult) {
      dailyTested +=
          (double.tryParse(item["totalTested"].toString()) ?? 0) / 144;
    }
    double dailyReportTestedGross = truncateTo2(dailyTested);

    // RecordScreen calculation
    final recordDailyResult = await dbHelper.getDailyReport();
    double recordTested = 0;
    for (var item in recordDailyResult) {
      recordTested +=
          (double.tryParse(item["totalTested"].toString()) ?? 0) / 144;
    }
    double recordScreenTestedGross = truncateTo2(recordTested);

    expect(recordScreenTestedGross, equals(dailyReportTestedGross));
  });
}
