import 'package:et/database/database.dart';
import 'package:et/models/production.dart';
import 'package:et/screens/input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:weight/models/machine_list_item.dart';
import 'package:weight/services/machine_storage_service.dart';
import 'package:weight/services/weight_storage_engine.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    WeightStorageEngine.resetInstance();
    await DatabaseHelper.instance.deleteAllProductions();
  });

  test(
      'DatabaseHelper deleteAllProductions deletes all production records and leaves Weight data untouched',
      () async {
    final p1 = Production(
      machine: 'A1',
      plant: 'Plant 1',
      productCode: 'PC001',
      good: 1000,
      reject: 50,
      qa: 95,
      sample: 10,
      tested: 1155,
    );
    final p2 = Production(
      machine: 'A2',
      plant: 'Plant 1',
      productCode: 'PC002',
      good: 2000,
      reject: 30,
      qa: 190,
      sample: 20,
      tested: 2240,
    );

    await DatabaseHelper.instance.insertProduction(p1);
    await DatabaseHelper.instance.insertProduction(p2);

    final weightA1 = MachineListItem(
      machineSeries: 'A1',
      rawAvgWeight: 166.0,
      convertedAvgWeight: 0.00166,
      previousGood: 5000.0,
      previousRejection: 120.0,
    );
    await MachineStorageService.saveMachineRecord(weightA1);

    expect((await DatabaseHelper.instance.getAllProductions()).length, 2);

    await DatabaseHelper.instance.deleteAllProductions();

    final remainingEt = await DatabaseHelper.instance.getAllProductions();
    expect(remainingEt.isEmpty, true);

    // Verify Weight List data remains intact in SharedPreferences key list_screen_machine_records_v2
    final savedWeightA1 = await MachineStorageService.getRecordForMachine('A1');
    expect(savedWeightA1, isNotNull);
    expect(savedWeightA1!.rawAvgWeight, 166.0);
    expect(savedWeightA1.previousGood, 5000.0);
  });

  test('DatabaseHelper deleteProduction removes individual record correctly',
      () async {
    final p1 = Production(
      machine: 'A1',
      plant: 'Plant 1',
      productCode: 'PC001',
      good: 1000,
      reject: 50,
      qa: 95,
      sample: 10,
      tested: 1155,
    );
    final p2 = Production(
      machine: 'A2',
      plant: 'Plant 1',
      productCode: 'PC002',
      good: 2000,
      reject: 30,
      qa: 190,
      sample: 20,
      tested: 2240,
    );

    final id1 = await DatabaseHelper.instance.insertProduction(p1);
    await DatabaseHelper.instance.insertProduction(p2);

    await DatabaseHelper.instance.deleteProduction(id1);

    final remaining = await DatabaseHelper.instance.getAllProductions();
    expect(remaining.length, 1);
    expect(remaining.first.machine, 'A2');
  });

  testWidgets(
      'InputSheet renders Delete All button and shows confirmation dialog',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        const MaterialApp(
          home: InputSheet(),
        ),
      );
      await Future.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(find.text('Delete All'), findsOneWidget);
    await tester.tap(find.text('Delete All'));
    await tester.pump();

    expect(find.text('Delete All Data?'), findsOneWidget);
    expect(find.text('Are you sure you want to delete all input data?'),
        findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });
}
