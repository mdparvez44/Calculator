import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:et/database/database.dart';
import 'package:et/models/production.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('Update Production record sample field test', () async {
    final dbHelper = DatabaseHelper.instance;
    await dbHelper.deleteAllProductions();

    // 1. Create initial record matching test case
    Production initial = Production(
      machine: "A1",
      plant: "TTK",
      productCode: "N53PM",
      good: 300,
      reject: 50,
      qa: 10,
      sample: 5,
      tested: 365,
    );

    int id = await dbHelper.insertProduction(initial);
    expect(id, greaterThan(0));

    // Read back initial record
    List<Production> records = await dbHelper.getAllProductions();
    expect(records.length, 1);
    expect(records.first.sample, 5);
    expect(records.first.tested, 365);

    // 2. Perform update (Sample: 5 -> 20)
    int oldSample = records.first.sample;
    int newSample = 20;

    expect(oldSample, 5);
    expect(newSample, 20);

    Production updated = Production(
      id: records.first.id,
      machine: "A1",
      plant: "TTK",
      productCode: "N53PM",
      good: 300,
      reject: 50,
      qa: 10,
      sample: newSample,
      tested: 300 + 50 + 10 + newSample, // 380
    );

    int count = await dbHelper.updateProduction(updated);
    expect(count, 1);

    // 3. Verify record read from database after update
    List<Production> updatedRecords = await dbHelper.getAllProductions();
    Production fetched = updatedRecords.firstWhere((r) => r.id == id);

    expect(fetched.machine, "A1");
    expect(fetched.good, 300);
    expect(fetched.reject, 50);
    expect(fetched.qa, 10);
    expect(fetched.sample, 20);
    expect(fetched.tested, 380);
  });
}
