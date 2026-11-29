import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/models/monthly_salary.dart';
import 'package:expense_tracker/services/pdf_statement_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PdfStatementService', () {
    test('builds valid PDF bytes with salary and expenses', () async {
      final bytes = await PdfStatementService.buildStatementPdfBytes(
        month: DateTime(2026, 11, 1),
        salary: const MonthlySalary(
          monthYear: '2026-11',
          amount: 50000.0,
          updatedAt: '2026-11-01T10:00:00',
        ),
        expenses: const [
          Expense(
            id: 1,
            title: 'Groceries',
            amount: 2500.0,
            category: 'Food',
            date: '2026-11-05',
            notes: 'Monthly stock',
          ),
          Expense(
            id: 2,
            title: 'Metro Pass',
            amount: 1200.0,
            category: 'Travel',
            date: '2026-11-10',
          ),
        ],
      );

      expect(bytes, isNotEmpty);
      // PDF files always start with "%PDF"
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('builds valid PDF bytes when salary is null and expenses are empty', () async {
      final bytes = await PdfStatementService.buildStatementPdfBytes(
        month: DateTime(2026, 11, 1),
        expenses: const [],
      );

      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });
}
