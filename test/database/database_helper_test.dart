import 'package:expense_tracker/database/database_helper.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/models/monthly_salary.dart';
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

  group('DatabaseHelper CRUD & aggregations', () {
    test('returns empty list and zero totals on a fresh database', () async {
      expect(await dbHelper.getAllExpenses(), isEmpty);
      expect(await dbHelper.getTotalSpending(), 0.0);
      expect(await dbHelper.getCurrentMonthSpending(), 0.0);
      expect(await dbHelper.getExpenseCount(), 0);
    });

    test('inserts, fetches, orders newest first, and fetches by ID', () async {
      final foodId = await dbHelper.insertExpense(
        const Expense(
          title: 'Lunch',
          amount: 250.0,
          category: 'Food',
          date: '2026-11-10',
          notes: 'Biryani',
        ),
      );
      final travelId = await dbHelper.insertExpense(
        const Expense(
          title: 'Cab Ride',
          amount: 420.50,
          category: 'Travel',
          date: '2026-11-28',
        ),
      );

      expect(foodId, greaterThan(0));
      expect(travelId, greaterThan(foodId));

      final all = await dbHelper.getAllExpenses();
      expect(all.length, 2);
      expect(all.first.title, 'Cab Ride');
      expect(all.last.title, 'Lunch');

      final fetched = await dbHelper.getExpenseById(foodId);
      expect(fetched, isNotNull);
      expect(fetched!.title, 'Lunch');
      expect(fetched.amount, 250.0);
      expect(fetched.notes, 'Biryani');

      final missing = await dbHelper.getExpenseById(9999);
      expect(missing, isNull);
    });

    test('updates an existing expense and returns 0 for nonexistent ID', () async {
      final id = await dbHelper.insertExpense(
        const Expense(
          title: 'Internet Bill',
          amount: 999.0,
          category: 'Bills',
          date: '2026-11-15',
        ),
      );

      final updatedRows = await dbHelper.updateExpense(
        Expense(
          id: id,
          title: 'Fiber Internet Bill',
          amount: 1099.0,
          category: 'Bills',
          date: '2026-11-16',
          notes: 'Monthly plan',
        ),
      );
      expect(updatedRows, 1);

      final fetched = await dbHelper.getExpenseById(id);
      expect(fetched!.title, 'Fiber Internet Bill');
      expect(fetched.amount, 1099.0);
      expect(fetched.notes, 'Monthly plan');

      final missingUpdate = await dbHelper.updateExpense(
        const Expense(
          id: 9999,
          title: 'Ghost',
          amount: 10.0,
          category: 'Other',
          date: '2026-11-16',
        ),
      );
      expect(missingUpdate, 0);
    });

    test('deletes an expense and handles nonexistent ID gracefully', () async {
      final id = await dbHelper.insertExpense(
        const Expense(
          title: 'Movie Tickets',
          amount: 600.0,
          category: 'Entertainment',
          date: '2026-11-22',
        ),
      );

      expect(await dbHelper.deleteExpense(id), 1);
      expect(await dbHelper.getExpenseById(id), isNull);
      expect(await dbHelper.deleteExpense(id), 0);
    });

    test('calculates total spending, monthly spending, and count accurately', () async {
      await dbHelper.insertExpense(
        const Expense(
          title: 'Groceries',
          amount: 1200.0,
          category: 'Food',
          date: '2026-11-05',
        ),
      );
      await dbHelper.insertExpense(
        const Expense(
          title: 'Train Ticket',
          amount: 800.0,
          category: 'Travel',
          date: '2026-11-18',
        ),
      );
      await dbHelper.insertExpense(
        const Expense(
          title: 'Old Medical Bill',
          amount: 500.0,
          category: 'Health',
          date: '2026-10-12',
        ),
      );

      expect(await dbHelper.getExpenseCount(), 3);
      expect(await dbHelper.getTotalSpending(), 2500.0);
      expect(
        await dbHelper.getCurrentMonthSpending(DateTime(2026, 11, 29)),
        2000.0,
      );
      expect(
        await dbHelper.getCurrentMonthSpending(DateTime(2026, 10, 15)),
        500.0,
      );
    });

    test('upserts and fetches monthly salary and filters expenses by month', () async {
      expect(await dbHelper.getMonthlySalary('2026-11'), isNull);

      await dbHelper.upsertMonthlySalary(
        const MonthlySalary(
          monthYear: '2026-11',
          amount: 45000.0,
          updatedAt: '2026-11-01T09:00:00',
        ),
      );
      final saved = await dbHelper.getMonthlySalary('2026-11');
      expect(saved, isNotNull);
      expect(saved!.amount, 45000.0);

      // Update existing month salary
      await dbHelper.upsertMonthlySalary(
        const MonthlySalary(
          monthYear: '2026-11',
          amount: 50000.0,
          updatedAt: '2026-11-10T09:00:00',
        ),
      );
      final updated = await dbHelper.getMonthlySalary('2026-11');
      expect(updated!.amount, 50000.0);

      await dbHelper.insertExpense(
        const Expense(
          title: 'Nov Lunch',
          amount: 300.0,
          category: 'Food',
          date: '2026-11-12',
        ),
      );
      await dbHelper.insertExpense(
        const Expense(
          title: 'Oct Rent',
          amount: 12000.0,
          category: 'Bills',
          date: '2026-10-02',
        ),
      );

      final novExpenses = await dbHelper.getExpensesByMonth(DateTime(2026, 11));
      expect(novExpenses.length, 1);
      expect(novExpenses.first.title, 'Nov Lunch');
    });
  });
}
