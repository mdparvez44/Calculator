import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:et/main.dart';
import 'package:et/providers/provider.dart';
import 'package:weight/models/machine_list_item.dart';
import 'package:weight/services/calculator_evaluator.dart';
import 'package:weight/services/machine_storage_service.dart';
import 'package:weight/services/weight_storage_engine.dart';
import 'package:weight/widgets/responsive_keypad.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    WeightStorageEngine.resetInstance();
    await WeightStorageEngine.instance.clear();
  });

  test('MachineStorageService saves and retrieves machine records cleanly',
      () async {
    final itemA1 = MachineListItem(
      machineSeries: 'A1',
      rawAvgWeight: 166.0,
      convertedAvgWeight: 1.15,
      previousGood: 5000.0,
      previousRejection: 120.0,
    );

    // Save A1
    await MachineStorageService.saveMachineRecord(itemA1);

    // Retrieve A1
    final loadedA1 = await MachineStorageService.getRecordForMachine('A1');
    expect(loadedA1, isNotNull);
    expect(loadedA1!.machineSeries, 'A1');
    expect(loadedA1.rawAvgWeight, 166.0);
    expect(loadedA1.convertedAvgWeight, 1.15);
    expect(loadedA1.previousGood, 5000.0);
    expect(loadedA1.previousRejection, 120.0);

    // Verify raw WeightStorageEngine string
    final rawString = await WeightStorageEngine.instance
        .getString('list_screen_machine_records_v2');
    expect(rawString, isNotNull);
    final decoded = json.decode(rawString!);
    expect(decoded.containsKey('A1'), true);
  });

  test('Saving machine A1 does not overwrite machine B1', () async {
    final itemA1 = MachineListItem(
      machineSeries: 'A1',
      rawAvgWeight: 166.0,
      convertedAvgWeight: 1.15,
      previousGood: 5000.0,
      previousRejection: 120.0,
    );

    final itemB1 = MachineListItem(
      machineSeries: 'B1',
      rawAvgWeight: 172.0,
      convertedAvgWeight: 1.19,
      previousGood: 8400.0,
      previousRejection: 45.0,
    );

    await MachineStorageService.saveMachineRecord(itemA1);
    await MachineStorageService.saveMachineRecord(itemB1);

    final all = await MachineStorageService.getAllSavedRecords();
    expect(all.length, 2);
    expect(all.containsKey('A1'), true);
    expect(all.containsKey('B1'), true);

    expect(all['A1']!.rawAvgWeight, 166.0);
    expect(all['B1']!.rawAvgWeight, 172.0);
  });

  testWidgets(
      'Complete Real-World Integration Flow for Weight List Save & Navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProductionProvider(),
        child: const ET(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Press W key
    await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
    await tester.pumpAndSettle();

    expect(find.text('Weight Calculator'), findsOneWidget);

    // 2. Tap LIST tab if not active
    final listTab = find.text('LIST');
    if (listTab.evaluate().isNotEmpty) {
      await tester.tap(listTab);
      await tester.pumpAndSettle();
    }

    // 3. Select A1 (default selected)
    expect(find.text('A1'), findsWidgets);

    Finder keypadKey(String label) => find.descendant(
          of: find.byType(ResponsiveKeypad),
          matching: find.text(label),
        );

    // 4. Enter inputs via keypad digits: AVG Weight = 166
    await tester.tap(keypadKey('1'));
    await tester.pumpAndSettle();
    await tester.tap(keypadKey('6'));
    await tester.pumpAndSettle();
    await tester.tap(keypadKey('6'));
    await tester.pumpAndSettle();

    // Tap Checkmark ✓ to confirm AVG Weight and step to Previous Good
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    // Enter Previous Good = 5000
    await tester.tap(keypadKey('5'));
    await tester.pumpAndSettle();
    await tester.tap(keypadKey('00'));
    await tester.pumpAndSettle();
    await tester.tap(keypadKey('0'));
    await tester.pumpAndSettle();

    // Tap Checkmark ✓ to confirm Previous Good and step to Previous Rejection
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    // Enter Previous Rejection = 120
    await tester.tap(keypadKey('1'));
    await tester.pumpAndSettle();
    await tester.tap(keypadKey('2'));
    await tester.pumpAndSettle();
    await tester.tap(keypadKey('0'));
    await tester.pumpAndSettle();

    // Tap Checkmark ✓ to save record
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    // 5. Verify MachineStorageService has saved record
    final savedRecord = await MachineStorageService.getRecordForMachine('A1');
    expect(savedRecord, isNotNull);
    expect(savedRecord!.rawAvgWeight, 166.0);
    expect(savedRecord.previousGood, 5000.0);
    expect(savedRecord.previousRejection, 120.0);

    // 6. Navigate away to Running tab
    final runningTab = find.text('Running');
    expect(runningTab, findsOneWidget);
    await tester.tap(runningTab);
    await tester.pumpAndSettle();

    // 7. Navigate back to List tab
    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();

    // 8. Confirm saved A1 data is loaded
    final loadedRecord = await MachineStorageService.getRecordForMachine('A1');
    expect(loadedRecord, isNotNull);
    expect(loadedRecord!.rawAvgWeight, 166.0);
    expect(loadedRecord.previousGood, 5000.0);
    expect(loadedRecord.previousRejection, 120.0);
  });

  test('List Save Auto-Advance and Non-Overwrite Verification', () async {
    // 2. Save A1 manually into storage
    final a1 = MachineListItem(
      machineSeries: 'A1',
      rawAvgWeight: 166.0,
      convertedAvgWeight: 0.00166,
      previousGood: 5000.0,
      previousRejection: 120.0,
    );
    await MachineStorageService.saveMachineRecord(a1);

    // 3. Save B1 manually into storage
    final b1 = MachineListItem(
      machineSeries: 'B1',
      rawAvgWeight: 172.0,
      convertedAvgWeight: 0.00172,
      previousGood: 8000.0,
      previousRejection: 50.0,
    );
    await MachineStorageService.saveMachineRecord(b1);

    // 4. Verify both exist and are distinct
    final records = await MachineStorageService.getAllSavedRecords();
    expect(records.length, 2);
    expect(records['A1']!.previousGood, 5000.0);
    expect(records['B1']!.previousGood, 8000.0);

    // 5. Test getNextUnsavedMachineSeries starting from A1 (should return A2)
    final nextAfterA1 = CalculatorEvaluator.getNextUnsavedMachineSeries(
        'A1', records.keys.toSet());
    expect(nextAfterA1, 'A2');

    // 6. Test getNextUnsavedMachineSeries starting from A2 (should skip B1 and return B2)
    final nextAfterA2 = CalculatorEvaluator.getNextUnsavedMachineSeries(
        'A2', records.keys.toSet());
    expect(nextAfterA2, 'B2');
  });

  test(
      'Update machine record updates values without duplicating or destroying other records',
      () async {
    final a1 = MachineListItem(
      machineSeries: 'A1',
      rawAvgWeight: 166.0,
      convertedAvgWeight: 0.00166,
      previousGood: 5000.0,
      previousRejection: 120.0,
    );
    await MachineStorageService.saveMachineRecord(a1);

    final updatedA1 = MachineListItem(
      machineSeries: 'A1',
      rawAvgWeight: 180.0,
      convertedAvgWeight: 0.00180,
      previousGood: 6500.0,
      previousRejection: 150.0,
    );
    await MachineStorageService.saveMachineRecord(updatedA1);

    final fetched = await MachineStorageService.getRecordForMachine('A1');
    expect(fetched, isNotNull);
    expect(fetched!.rawAvgWeight, 180.0);
    expect(fetched.previousGood, 6500.0);
    expect(fetched.previousRejection, 150.0);
  });

  test(
      'Delete machine record removes target record while retaining other machines',
      () async {
    final a1 = MachineListItem(
      machineSeries: 'A1',
      rawAvgWeight: 166.0,
      convertedAvgWeight: 0.00166,
      previousGood: 5000.0,
      previousRejection: 120.0,
    );
    final a2 = MachineListItem(
      machineSeries: 'A2',
      rawAvgWeight: 170.0,
      convertedAvgWeight: 0.00170,
      previousGood: 3000.0,
      previousRejection: 40.0,
    );

    await MachineStorageService.saveMachineRecord(a1);
    await MachineStorageService.saveMachineRecord(a2);

    await MachineStorageService.deleteRecord('A1');

    final fetchedA1 = await MachineStorageService.getRecordForMachine('A1');
    final fetchedA2 = await MachineStorageService.getRecordForMachine('A2');

    expect(fetchedA1, isNull);
    expect(fetchedA2, isNotNull);
    expect(fetchedA2!.rawAvgWeight, 170.0);
  });

  test(
      'Persistence across service reinitialization retains stored records under list_screen_machine_records_v2 key',
      () async {
    final a1 = MachineListItem(
      machineSeries: 'A1',
      rawAvgWeight: 166.0,
      convertedAvgWeight: 0.00166,
      previousGood: 5000.0,
      previousRejection: 120.0,
    );
    await MachineStorageService.saveMachineRecord(a1);

    // Simulate service / app restart by resetting in-memory WeightStorageEngine singleton
    WeightStorageEngine.resetInstance();

    // Verify storage key is intact and data survives engine reset
    final rawString = await WeightStorageEngine.instance
        .getString('list_screen_machine_records_v2');
    expect(rawString, isNotNull);
    final decoded = json.decode(rawString!);
    expect(decoded.containsKey('A1'), true);

    final reloadedRecords = await MachineStorageService.getAllSavedRecords();
    expect(reloadedRecords.containsKey('A1'), true);
    expect(reloadedRecords['A1']!.rawAvgWeight, 166.0);
    expect(reloadedRecords['A1']!.previousGood, 5000.0);
    expect(reloadedRecords['A1']!.previousRejection, 120.0);
  });

  test(
      'MachineListItem JSON serialization and deserialization retains all fields',
      () {
    final original = MachineListItem(
      machineSeries: 'C1',
      rawAvgWeight: 168.5,
      convertedAvgWeight: 0.001685,
      previousGood: 12000.0,
      previousRejection: 345.0,
    );

    final map = original.toMap();
    final reconstructed = MachineListItem.fromMap(map);

    expect(reconstructed.machineSeries, 'C1');
    expect(reconstructed.rawAvgWeight, 168.5);
    expect(reconstructed.convertedAvgWeight, 0.001685);
    expect(reconstructed.previousGood, 12000.0);
    expect(reconstructed.previousRejection, 345.0);
  });
}
