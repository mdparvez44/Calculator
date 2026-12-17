import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:et/main.dart';
import 'package:et/providers/provider.dart';
import 'package:weight/models/machine_list_item.dart';
import 'package:weight/services/calculator_evaluator.dart';
import 'package:weight/services/temporary_state_service.dart';
import 'package:weight/services/weight_storage_engine.dart';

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

  group('Weight Evaluator & Formulas', () {
    test('AVG Weight conversion formula: raw / 100000.0', () {
      expect(CalculatorEvaluator.convertAverageWeight(166.0), 0.00166);
      expect(CalculatorEvaluator.convertAverageWeight(155.0), 0.00155);
      expect(CalculatorEvaluator.convertAverageWeight(0.0), 0.0);
    });

    test('Fresh Q.C calculation formula: enteredQc * 95.0', () {
      expect(CalculatorEvaluator.calculateQcResult(0.0), 0.0);
      expect(CalculatorEvaluator.calculateQcResult(1.0), 95.0);
      expect(CalculatorEvaluator.calculateQcResult(2.0), 190.0);
    });

    test('Running Bin complete output formulas and component truncation', () {
      final listRecord = MachineListItem(
        machineSeries: 'A1',
        rawAvgWeight: 166.0,
        convertedAvgWeight: 0.00166,
        previousGood: 5000.0,
        previousRejection: 120.0,
      );

      final output = CalculatorEvaluator.computeRunningBinOutput(
        listRecord: listRecord,
        goodWeight: 10.0,
        rejectionWeight: 0.5,
        selectedOption: 0.21,
      );

      expect(output.machineSeries, 'A1');
      expect(output.rawAvgWeight, 166.0);
      expect(output.convertedAvgWeight, 0.00166);
      expect(output.previousGood, 5000.0);
      expect(output.previousRejection, 120.0);

      // Total Good = (10 - 0.1) / 0.00166 = 5963.85542169...
      expect(output.totalGood, closeTo(5963.855, 0.01));
      // Current Good = 5963.855... - 5000 = 963.855...
      expect(output.currentGood, closeTo(963.855, 0.01));
      // Current Rejection = (0.5 - 0.21) / 0.00166 = 174.698795...
      expect(output.currentRejection, closeTo(174.698, 0.01));
      // Total Rejection = 174.698... + 120 = 294.698...
      expect(output.totalRejection, closeTo(294.698, 0.01));

      // Truncated Total Tested = trunc(5963.855) + trunc(294.698) + 95 = 5963 + 294 + 95 = 6352
      expect(output.totalTested, 6352.0);
      // Truncated Current Total = trunc(963.855) + trunc(174.698) + 95 = 963 + 174 + 95 = 1232
      expect(output.currentTotal, 1232.0);
    });

    test('Fresh Bin complete output formulas', () {
      final output = CalculatorEvaluator.computeFreshBinOutput(
        rawAvgWeight: 166.0,
        goodWeight: 10.0,
        rejectionWeight: 0.5,
        enteredQc: 1.0,
        selectedOption: 0.21,
      );

      expect(output.rawAvgWeight, 166.0);
      expect(output.convertedAvgWeight, 0.00166);
      expect(output.goodWeight, 10.0);
      expect(output.rejectionWeight, 0.5);
      expect(output.enteredQc, 1.0);
      expect(output.qcResult, 95.0);

      // Total Good = (10 - 0.1) / 0.00166 = 5963.855... -> trunc = 5963
      expect(output.totalGood, closeTo(5963.855, 0.01));
      // Total Rejection = (0.5 - 0.21) / 0.00166 = 174.698... -> trunc = 174
      expect(output.totalRejection, closeTo(174.698, 0.01));

      // Total Tested = 5963 + 174 + 95 = 6232
      expect(output.totalTested, 6232.0);
    });

    test('Auto-advance helper getNextUnsavedMachineSeries skips saved machines',
        () {
      final savedSet = {'A1', 'A2', 'B1'};
      final nextUnsaved =
          CalculatorEvaluator.getNextUnsavedMachineSeries('A1', savedSet);
      expect(nextUnsaved, 'B2');
    });

    test('areAllMachinesSaved returns true only when all 26 machines exist',
        () {
      final all26 = Set<String>.from(CalculatorEvaluator.machineSeriesList);
      expect(CalculatorEvaluator.areAllMachinesSaved(all26), true);

      final partial = {'A1', 'A2'};
      expect(CalculatorEvaluator.areAllMachinesSaved(partial), false);
    });
  });

  group('Temporary State Service Persistence', () {
    test('Saves, restores, and clears List temporary draft state', () async {
      await TemporaryStateService.saveListTempState(
        selectedMachine: 'B1',
        avgWeight: '170',
        prevGood: '6000',
        prevRej: '80',
        activeField: 'previousGood',
        hasTemporaryInput: true,
      );

      final restored = await TemporaryStateService.getListTempState();
      expect(restored, isNotNull);
      expect(restored!['selectedMachine'], 'B1');
      expect(restored['avgWeight'], '170');
      expect(restored['prevGood'], '6000');
      expect(restored['prevRej'], '80');
      expect(restored['activeField'], 'previousGood');

      await TemporaryStateService.clearListTempState();
      final cleared = await TemporaryStateService.getListTempState();
      expect(cleared, isNull);
    });
  });

  group('Navigation ET to Weight & Back', () {
    testWidgets(
        'W button on ET keypad opens Weight Calculator and Back returns to ET',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ProductionProvider(),
          child: const ET(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ET'), findsOneWidget);

      // Press W button on ET keypad
      final wButton = find.widgetWithText(ElevatedButton, 'W');
      expect(wButton, findsOneWidget);
      await tester.tap(wButton);
      await tester.pumpAndSettle();

      // Verify Weight Calculator screen opened
      expect(find.text('Weight Calculator'), findsOneWidget);

      // Press Back arrow on Weight AppBar
      final backButton = find.byIcon(Icons.arrow_back);
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Verify returned to ET Calculator
      expect(find.text('ET'), findsOneWidget);
    });
  });
}
