import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/expense.dart';
import '../models/monthly_salary.dart';
import '../utils/app_constants.dart';

class ExpenseDatabaseException implements Exception {
  final String message;

  const ExpenseDatabaseException(this.message);

  @override
  String toString() => message;
}

class DatabaseHelper {
  DatabaseHelper._internal({String? customPath}) : _customPath = customPath;

  static final DatabaseHelper instance = DatabaseHelper._internal();

  /// Creates an isolated instance for automated tests (e.g. with
  /// [inMemoryDatabasePath]).
  factory DatabaseHelper.forTesting({required String customPath}) {
    return DatabaseHelper._internal(customPath: customPath);
  }

  final String? _customPath;
  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      final String dbPath;
      if (_customPath != null) {
        dbPath = _customPath;
      } else {
        final databasesDir = await getDatabasesPath();
        dbPath = p.join(databasesDir, AppConstants.databaseName);
      }

      return await openDatabase(
        dbPath,
        version: AppConstants.databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Unable to initialize local database. Please restart the app.',
      );
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.expensesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        notes TEXT
      )
    ''');

    await _createSalariesTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSalariesTable(db);
    }
  }

  Future<void> _createSalariesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${AppConstants.salariesTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month_year TEXT NOT NULL UNIQUE,
        amount REAL NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  /// Inserts a new [Expense] record and returns the generated row ID.
  Future<int> insertExpense(Expense expense) async {
    try {
      final db = await database;
      final map = expense.toMap()..remove('id');
      return await db.insert(
        AppConstants.expensesTable,
        map,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to save expense. Please try again.',
      );
    }
  }

  /// Fetches all expenses ordered with the newest expenses first.
  Future<List<Expense>> getAllExpenses() async {
    try {
      final db = await database;
      final maps = await db.query(
        AppConstants.expensesTable,
        orderBy: 'date DESC, id DESC',
      );
      return maps.map(Expense.fromMap).toList();
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to load expense history. Please try again.',
      );
    }
  }

  /// Fetches the most recent expenses up to [limit].
  Future<List<Expense>> getRecentExpenses({int limit = 5}) async {
    try {
      final db = await database;
      final maps = await db.query(
        AppConstants.expensesTable,
        orderBy: 'date DESC, id DESC',
        limit: limit,
      );
      return maps.map(Expense.fromMap).toList();
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to load recent transactions.',
      );
    }
  }

  /// Fetches a single expense by its [id], or returns `null` if not found.
  Future<Expense?> getExpenseById(int id) async {
    try {
      final db = await database;
      final maps = await db.query(
        AppConstants.expensesTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (maps.isEmpty) {
        return null;
      }
      return Expense.fromMap(maps.first);
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to retrieve the selected expense.',
      );
    }
  }

  /// Updates an existing [Expense] record and returns the number of rows
  /// affected.
  Future<int> updateExpense(Expense expense) async {
    if (expense.id == null) {
      throw const ExpenseDatabaseException(
        'Cannot update an expense without a valid ID.',
      );
    }
    try {
      final db = await database;
      final map = expense.toMap()..remove('id');
      return await db.update(
        AppConstants.expensesTable,
        map,
        where: 'id = ?',
        whereArgs: [expense.id],
      );
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to update expense. Please try again.',
      );
    }
  }

  /// Deletes the expense matching [id] and returns the number of rows deleted.
  Future<int> deleteExpense(int id) async {
    try {
      final db = await database;
      return await db.delete(
        AppConstants.expensesTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to delete expense. Please try again.',
      );
    }
  }

  /// Calculates the total spending across all recorded expenses.
  Future<double> getTotalSpending() async {
    try {
      final db = await database;
      final result = await db.rawQuery(
        'SELECT COALESCE(SUM(amount), 0.0) AS total '
        'FROM ${AppConstants.expensesTable}',
      );
      if (result.isEmpty) return 0.0;
      return (result.first['total'] as num?)?.toDouble() ?? 0.0;
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to calculate total spending.',
      );
    }
  }

  /// Calculates total spending for the calendar month of [referenceDate]
  /// (defaults to the current month).
  Future<double> getCurrentMonthSpending([DateTime? referenceDate]) async {
    try {
      final db = await database;
      final now = referenceDate ?? DateTime.now();
      final monthPrefix =
          '${now.year.toString().padLeft(4, '0')}-'
          '${now.month.toString().padLeft(2, '0')}-%';

      final result = await db.rawQuery(
        'SELECT COALESCE(SUM(amount), 0.0) AS total '
        'FROM ${AppConstants.expensesTable} '
        'WHERE date LIKE ?',
        [monthPrefix],
      );
      if (result.isEmpty) return 0.0;
      return (result.first['total'] as num?)?.toDouble() ?? 0.0;
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to calculate monthly spending.',
      );
    }
  }

  /// Returns the total number of recorded expenses.
  Future<int> getExpenseCount() async {
    try {
      final db = await database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) AS count FROM ${AppConstants.expensesTable}',
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to count recorded expenses.',
      );
    }
  }

  /// Fetches all expenses recorded in the calendar month of [referenceDate],
  /// ordered newest first.
  Future<List<Expense>> getExpensesByMonth(DateTime referenceDate) async {
    try {
      final db = await database;
      final monthPrefix = '${AppConstants.formatMonthKey(referenceDate)}-%';
      final maps = await db.query(
        AppConstants.expensesTable,
        where: 'date LIKE ?',
        whereArgs: [monthPrefix],
        orderBy: 'date DESC, id DESC',
      );
      return maps.map(Expense.fromMap).toList();
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to load monthly expenses.',
      );
    }
  }

  /// Saves or updates the monthly salary for [salary.monthYear] (`yyyy-MM`).
  Future<int> upsertMonthlySalary(MonthlySalary salary) async {
    try {
      final db = await database;
      final map = salary.toMap()..remove('id');
      return await db.insert(
        AppConstants.salariesTable,
        map,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to save monthly salary. Please try again.',
      );
    }
  }

  /// Retrieves the saved monthly salary for [monthYear] (`yyyy-MM`),
  /// or `null` if none has been uploaded yet.
  Future<MonthlySalary?> getMonthlySalary(String monthYear) async {
    try {
      final db = await database;
      final maps = await db.query(
        AppConstants.salariesTable,
        where: 'month_year = ?',
        whereArgs: [monthYear],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return MonthlySalary.fromMap(maps.first);
    } catch (_) {
      throw const ExpenseDatabaseException(
        'Failed to load monthly salary.',
      );
    }
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }
}
