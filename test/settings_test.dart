import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:et/services/settings_service.dart';
import 'package:weight/services/calculator_evaluator.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    SettingsService.resetInstance();
    await SettingsService.instance.init();
  });

  group('Global Settings System Tests', () {
    test('Initial default values are correctly populated from application defaults', () async {
      final service = SettingsService.instance;
      expect(service.machines.length, 26);
      expect(service.machines.contains('A1'), isTrue);
      expect(service.machines.contains('M2'), isTrue);

      expect(service.plants, containsAll(['TTK', 'A', 'B', 'C', 'D', 'E', 'F', 'G']));
      expect(service.rejectionOptions, containsAll(['0.21', '3', '3.4', 'CSTM']));
      expect(service.enabledGoodOptions, containsAll(['0.1', 'CSTM']));
      expect(service.qcConstant, 95.0);
    });

    test('Machine add, remove, and duplicate validation', () async {
      final service = SettingsService.instance;

      // Add valid machine
      final err1 = await service.addMachine('M3');
      expect(err1, isNull);
      expect(service.machines.contains('M3'), isTrue);
      expect(CalculatorEvaluator.machineSeriesList.contains('M3'), isTrue);

      // Duplicate add
      final errDup = await service.addMachine('m3');
      expect(errDup, isNotNull);

      // Empty add
      final errEmpty = await service.addMachine('   ');
      expect(errEmpty, isNotNull);

      // Remove machine
      await service.removeMachine('M3');
      expect(service.machines.contains('M3'), isFalse);
      expect(CalculatorEvaluator.machineSeriesList.contains('M3'), isFalse);
    });

    test('Product Code add, remove, and validation', () async {
      final service = SettingsService.instance;

      final err = await service.addProductCode('NEWPROD');
      expect(err, isNull);
      expect(service.productCodes.contains('NEWPROD'), isTrue);

      final errDup = await service.addProductCode('newprod');
      expect(errDup, isNotNull);

      await service.removeProductCode('NEWPROD');
      expect(service.productCodes.contains('NEWPROD'), isFalse);
    });

    test('Plant add, remove, and validation', () async {
      final service = SettingsService.instance;

      final err = await service.addPlant('H');
      expect(err, isNull);
      expect(service.plants.contains('H'), isTrue);

      await service.removePlant('H');
      expect(service.plants.contains('H'), isFalse);
    });

    test('Rejection Options add, remove, and CSTM permanency', () async {
      final service = SettingsService.instance;

      // Add option 5.5
      final err = await service.addRejectionOption('5.5');
      expect(err, isNull);
      expect(service.rejectionOptions.contains('5.5'), isTrue);

      // Invalid option
      final errInvalid = await service.addRejectionOption('-1.2');
      expect(errInvalid, isNotNull);

      // Remove 5.5
      await service.removeRejectionOption('5.5');
      expect(service.rejectionOptions.contains('5.5'), isFalse);

      // Attempt to remove CSTM
      await service.removeRejectionOption('CSTM');
      expect(service.rejectionOptions.contains('CSTM'), isTrue);
    });

    test('Good Options add, enable/disable, remove, and CSTM permanency', () async {
      final service = SettingsService.instance;

      // Add option 0.2
      final err = await service.addGoodOption('0.2');
      expect(err, isNull);
      expect(service.enabledGoodOptions.contains('0.2'), isTrue);

      // Disable 0.2
      await service.toggleGoodOption('0.2', false);
      expect(service.enabledGoodOptions.contains('0.2'), isFalse);

      // Enable 0.2
      await service.toggleGoodOption('0.2', true);
      expect(service.enabledGoodOptions.contains('0.2'), isTrue);

      // Remove 0.2
      await service.removeGoodOption('0.2');
      expect(service.enabledGoodOptions.contains('0.2'), isFalse);

      // CSTM cannot be removed
      await service.removeGoodOption('CSTM');
      expect(service.goodOptions.any((g) => g.value == 'CSTM'), isTrue);
    });

    test('Q.C constant update and calculation propagation', () async {
      final service = SettingsService.instance;
      expect(service.qcConstant, 95.0);

      // Fresh calculation at default 95
      expect(CalculatorEvaluator.calculateQcResult(1.0), 95.0);
      expect(CalculatorEvaluator.calculateTotalTested(100.0, 10.0), 100.0 + 10.0 + 95.0);

      // Update QC to 100
      final err = await service.updateQcConstant(100.0);
      expect(err, isNull);
      expect(service.qcConstant, 100.0);

      // Verify propagation into calculations
      expect(CalculatorEvaluator.calculateQcResult(1.0), 100.0);
      expect(CalculatorEvaluator.calculateTotalTested(100.0, 10.0), 100.0 + 10.0 + 100.0);
    });

    test('Settings survive simulated app restart', () async {
      final service = SettingsService.instance;
      await service.addMachine('X9');
      await service.updateQcConstant(105.0);

      // Simulate restart
      SettingsService.resetInstance();
      await SettingsService.instance.init();

      expect(SettingsService.instance.machines.contains('X9'), isTrue);
      expect(SettingsService.instance.qcConstant, 105.0);
    });
  });
}
