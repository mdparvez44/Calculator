import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:et/providers/provider.dart';
import 'package:et/widgets/totals_display.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  test('Current total calculates live input correctly', () {
    final provider = ProductionProvider();
    expect(provider.currentTotal, 0);

    provider.selectField(0); // Good
    provider.addNumber("5");
    provider.addNumber("0");
    provider.addNumber("0"); // good = 500

    provider.selectField(1); // Reject
    provider.addNumber("4");
    provider.addNumber("0"); // reject = 40

    provider.selectField(3); // Sample
    provider.addNumber("3"); // sample = 3

    // Current Total = 500 + 40 + 0 + 3 = 543
    expect(provider.currentTotal, 543);

    provider.clearAll();
    expect(provider.currentTotal, 0);
  });

  testWidgets('TotalsDisplay widget renders numbers without text headings',
      (WidgetTester tester) async {
    final provider = ProductionProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<ProductionProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: Scaffold(
            body: TotalsDisplay(),
          ),
        ),
      ),
    );

    expect(find.text("Current Total"), findsNothing);
    expect(find.text("Previous Total"), findsNothing);
    expect(find.text("0"), findsNWidgets(2)); // Both 0 numbers displayed
  });
}
