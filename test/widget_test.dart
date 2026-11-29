import 'package:expense_tracker/database/database_helper.dart';
import 'package:expense_tracker/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseHelper dbHelper;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    dbHelper = DatabaseHelper.forTesting(customPath: inMemoryDatabasePath);
  });

  tearDown(() async {
    await dbHelper.close();
  });

  testWidgets('App launches, validates form, adds expenses, and updates UI',
      (WidgetTester tester) async {
    await tester.pumpWidget(ExpenseTrackerApp(databaseHelper: dbHelper));
    await tester.pumpAndSettle();

    // Dashboard starts empty with zero expenses.
    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('No recent expenses'), findsOneWidget);

    // Navigate to Add Expense tab.
    await tester.tap(find.text('Add Expense'));
    await tester.pumpAndSettle();

    // Submitting empty form shows validation errors.
    await tester.tap(find.text('Save Expense'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter an expense title.'), findsOneWidget);
    expect(find.text('Please enter an amount.'), findsOneWidget);

    // Enter a valid Food expense and save.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Expense Title *'),
      'Office Lunch',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount *'),
      '250',
    );
    await tester.tap(find.text('Save Expense'));
    await tester.pumpAndSettle();

    expect(find.text('Expense saved successfully.'), findsOneWidget);

    // Switch to Expenses tab and verify it appears.
    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    expect(find.text('Office Lunch'), findsOneWidget);

    // Switch to Home tab and verify recent transaction appears.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Office Lunch'), findsOneWidget);
  });
}
