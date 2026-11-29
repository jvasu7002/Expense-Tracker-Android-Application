import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Expense Tracker';
  static const String appSubtitle = 'Personal Finance Manager';

  // Database constants
  static const String databaseName = 'expense_tracker.db';
  static const int databaseVersion = 2;
  static const String expensesTable = 'expenses';
  static const String salariesTable = 'monthly_salaries';

  // Exact 8 supported categories
  static const List<String> categories = [
    'Food',
    'Travel',
    'Shopping',
    'Bills',
    'Entertainment',
    'Health',
    'Education',
    'Other',
  ];

  static const Map<String, IconData> categoryIcons = {
    'Food': Icons.restaurant_rounded,
    'Travel': Icons.directions_car_rounded,
    'Shopping': Icons.shopping_bag_rounded,
    'Bills': Icons.receipt_long_rounded,
    'Entertainment': Icons.movie_rounded,
    'Health': Icons.medical_services_rounded,
    'Education': Icons.school_rounded,
    'Other': Icons.category_rounded,
  };

  static IconData getCategoryIcon(String category) {
    return categoryIcons[category] ?? Icons.category_rounded;
  }

  // Formatting helpers
  static final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final DateFormat _storageDateFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');

  static String formatCurrency(double amount) {
    return _currencyFormatter.format(amount);
  }

  static String formatDateForStorage(DateTime date) {
    return _storageDateFormat.format(date);
  }

  static DateTime parseStoredDate(String dateString) {
    try {
      return _storageDateFormat.parseStrict(dateString);
    } catch (_) {
      return DateTime.tryParse(dateString) ?? DateTime.now();
    }
  }

  static String formatDateForDisplay(String storedDate) {
    final parsed = parseStoredDate(storedDate);
    return _displayDateFormat.format(parsed);
  }

  static String formatDateTimeForDisplay(DateTime date) {
    return _displayDateFormat.format(date);
  }

  static String formatCurrentMonthLabel([DateTime? date]) {
    return _monthYearFormat.format(date ?? DateTime.now());
  }

  static String formatMonthKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}';
  }
}
