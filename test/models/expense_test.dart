import 'package:expense_tracker/models/expense.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Expense model', () {
    test('toMap serializes fields and trims whitespace', () {
      const expense = Expense(
        id: 1,
        title: '  Team Lunch  ',
        amount: 450.50,
        category: 'Food',
        date: '2026-11-29',
        notes: '  Paid via UPI  ',
      );

      final map = expense.toMap();

      expect(map['id'], 1);
      expect(map['title'], 'Team Lunch');
      expect(map['amount'], 450.50);
      expect(map['category'], 'Food');
      expect(map['date'], '2026-11-29');
      expect(map['notes'], 'Paid via UPI');
    });

    test('toMap omits id when null and converts blank notes to null', () {
      const expense = Expense(
        title: 'Metro Ticket',
        amount: 60.0,
        category: 'Travel',
        date: '2026-11-29',
        notes: '   ',
      );

      final map = expense.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map['notes'], isNull);
    });

    test('fromMap deserializes integer and double amounts properly', () {
      final expense = Expense.fromMap({
        'id': 7,
        'title': 'Books',
        'amount': 300,
        'category': 'Education',
        'date': '2026-11-20',
        'notes': 'Flutter guide',
      });

      expect(expense.id, 7);
      expect(expense.title, 'Books');
      expect(expense.amount, 300.0);
      expect(expense.category, 'Education');
      expect(expense.date, '2026-11-20');
      expect(expense.notes, 'Flutter guide');
    });

    test('copyWith updates specified fields and supports clearNotes', () {
      const original = Expense(
        id: 2,
        title: 'Coffee',
        amount: 120.0,
        category: 'Food',
        date: '2026-11-29',
        notes: 'Morning cafe',
      );

      final updated = original.copyWith(
        amount: 150.0,
        clearNotes: true,
      );

      expect(updated.id, 2);
      expect(updated.title, 'Coffee');
      expect(updated.amount, 150.0);
      expect(updated.category, 'Food');
      expect(updated.date, '2026-11-29');
      expect(updated.notes, isNull);
    });
  });
}
