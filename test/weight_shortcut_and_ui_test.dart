import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:et/main.dart';
import 'package:et/providers/provider.dart';
import 'package:et/screens/input.dart';
import 'package:flutter/material.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('Pressing W key opens Weight Calculator screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProductionProvider(),
        child: const ET(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ET'), findsOneWidget);

    // Send physical key W event
    await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
    await tester.pumpAndSettle();

    // Verify Weight Calculator screen opens
    expect(find.text('Weight Calculator'), findsOneWidget);
  });

  testWidgets('Tapping W keypad button opens Weight Calculator screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProductionProvider(),
        child: const ET(),
      ),
    );
    await tester.pumpAndSettle();

    // Find W button on keypad and tap it
    final wButton = find.widgetWithText(ElevatedButton, 'W');
    expect(wButton, findsOneWidget);
    await tester.tap(wButton);
    await tester.pumpAndSettle();

    // Verify Weight Calculator screen opens
    expect(find.text('Weight Calculator'), findsOneWidget);
  });

  testWidgets('ET AppBar does not contain a visible W button',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ProductionProvider(),
          child: const ET(),
        ),
      );
      await Future.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    // Verify there is no visible text 'W' in IconButton/AppBar
    expect(find.widgetWithText(IconButton, 'W'), findsNothing);
  });

  testWidgets('InputSheet has Delete All button and shows confirmation dialog',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        const MaterialApp(
          home: InputSheet(),
        ),
      );
      await Future.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(find.text('Delete All'), findsOneWidget);
    expect(find.text('Import Excel'), findsOneWidget);
    expect(find.text('Export Excel'), findsOneWidget);

    // Tap Delete All button
    await tester.tap(find.text('Delete All'));
    await tester.pumpAndSettle();

    // Verify confirmation dialog options
    expect(find.text('Delete All Data?'), findsOneWidget);
    expect(find.text('Are you sure you want to delete all input data?'),
        findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);

    // Tap Cancel button
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Dialog closes without error
    expect(find.text('Delete All Data?'), findsNothing);
  });
}
