import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/database_helper.dart';
import '../models/expense.dart';
import '../models/monthly_salary.dart';
import '../services/pdf_statement_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../widgets/expense_card.dart';

class MonthlyStatementScreen extends StatefulWidget {
  final int refreshVersion;
  final VoidCallback onDataChanged;
  final DatabaseHelper? databaseHelper;

  const MonthlyStatementScreen({
    super.key,
    required this.refreshVersion,
    required this.onDataChanged,
    this.databaseHelper,
  });

  @override
  State<MonthlyStatementScreen> createState() => _MonthlyStatementScreenState();
}

class _MonthlyStatementScreenState extends State<MonthlyStatementScreen> {
  final _salaryFormKey = GlobalKey<FormState>();
  final _salaryController = TextEditingController();

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  List<Expense> _monthlyExpenses = [];
  MonthlySalary? _monthlySalary;
  bool _isLoading = true;
  bool _isSavingSalary = false;
  bool _isExportingPdf = false;
  String? _errorMessage;

  DatabaseHelper get _db => widget.databaseHelper ?? DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _loadMonthlyData();
  }

  @override
  void didUpdateWidget(covariant MonthlyStatementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshVersion != widget.refreshVersion) {
      _loadMonthlyData();
    }
  }

  @override
  void dispose() {
    _salaryController.dispose();
    super.dispose();
  }

  Future<void> _loadMonthlyData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final monthKey = AppConstants.formatMonthKey(_selectedMonth);
      final results = await Future.wait<dynamic>([
        _db.getExpensesByMonth(_selectedMonth),
        _db.getMonthlySalary(monthKey),
      ]);

      if (!mounted) return;
      final expenses = results[0] as List<Expense>;
      final salary = results[1] as MonthlySalary?;

      setState(() {
        _monthlyExpenses = expenses;
        _monthlySalary = salary;
        _salaryController.text =
            salary != null ? salary.amount.toStringAsFixed(2) : '';
        _isLoading = false;
      });
    } on ExpenseDatabaseException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Unable to load monthly statement data.';
        _isLoading = false;
      });
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
      );
    });
    _loadMonthlyData();
  }

  Future<void> _saveSalary() async {
    if (!(_salaryFormKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSavingSalary = true;
    });

    try {
      final amount = double.parse(_salaryController.text.trim());
      final monthKey = AppConstants.formatMonthKey(_selectedMonth);
      final salary = MonthlySalary(
        monthYear: monthKey,
        amount: amount,
        updatedAt: DateTime.now().toIso8601String(),
      );

      await _db.upsertMonthlySalary(salary);
      if (!mounted) return;

      FocusScope.of(context).unfocus();
      widget.onDataChanged();
      await _loadMonthlyData();

      if (!mounted) return;
      _showSnackBar(
        'Monthly salary saved for ${AppConstants.formatCurrentMonthLabel(_selectedMonth)}.',
      );
    } on ExpenseDatabaseException catch (e) {
      if (!mounted) return;
      _showSnackBar(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Unable to save monthly salary.', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSavingSalary = false;
        });
      }
    }
  }

  Future<void> _downloadPdfStatement() async {
    setState(() {
      _isExportingPdf = true;
    });

    try {
      await PdfStatementService.downloadMonthlyStatement(
        month: _selectedMonth,
        expenses: _monthlyExpenses,
        salary: _monthlySalary,
      );
      if (!mounted) return;
      _showSnackBar(
        'Monthly PDF statement generated for ${AppConstants.formatCurrentMonthLabel(_selectedMonth)}.',
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Failed to generate PDF statement. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExportingPdf = false;
        });
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSpent =
        _monthlyExpenses.fold<double>(0.0, (sum, e) => sum + e.amount);
    final salaryAmount = _monthlySalary?.amount;
    final remaining =
        salaryAmount != null ? salaryAmount - totalSpent : null;
    final progress = (salaryAmount != null && salaryAmount > 0)
        ? (totalSpent / salaryAmount).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Salary & Statements'),
        actions: [
          IconButton(
            onPressed: _loadMonthlyData,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 48,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _loadMonthlyData,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadMonthlyData,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Month switcher
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    onPressed: () => _changeMonth(-1),
                                    tooltip: 'Previous Month',
                                    icon: const Icon(
                                      Icons.chevron_left_rounded,
                                    ),
                                  ),
                                  Text(
                                    AppConstants.formatCurrentMonthLabel(
                                      _selectedMonth,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _changeMonth(1),
                                    tooltip: 'Next Month',
                                    icon: const Icon(
                                      Icons.chevron_right_rounded,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Upload / Update Monthly Salary card
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Form(
                                key: _salaryFormKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.account_balance_rounded,
                                          color: AppColors.primary,
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Monthly Salary',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Upload or update your salary for ${AppConstants.formatCurrentMonthLabel(_selectedMonth)}.',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    TextFormField(
                                      controller: _salaryController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'^\d*\.?\d{0,2}'),
                                        ),
                                      ],
                                      decoration: const InputDecoration(
                                        labelText: 'Monthly Salary Amount *',
                                        hintText: 'e.g. 50000.00',
                                        prefixIcon: Icon(
                                          Icons.currency_rupee_rounded,
                                        ),
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Please enter your monthly salary.';
                                        }
                                        final parsed =
                                            double.tryParse(value.trim());
                                        if (parsed == null) {
                                          return 'Please enter a valid number.';
                                        }
                                        if (parsed <= 0) {
                                          return 'Salary must be greater than zero.';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    FilledButton.icon(
                                      onPressed:
                                          _isSavingSalary ? null : _saveSalary,
                                      icon: _isSavingSalary
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.upload_rounded,
                                            ),
                                      label: Text(
                                        _isSavingSalary
                                            ? 'Saving...'
                                            : (_monthlySalary == null
                                                ? 'Upload Salary'
                                                : 'Update Salary'),
                                      ),
                                      style: FilledButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Monthly Summary & PDF Download card
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'Monthly Summary',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _summaryRow(
                                    'Salary',
                                    salaryAmount != null
                                        ? AppConstants.formatCurrency(
                                            salaryAmount,
                                          )
                                        : 'Not uploaded',
                                    AppColors.primary,
                                  ),
                                  const SizedBox(height: 8),
                                  _summaryRow(
                                    'Total Expenses (${_monthlyExpenses.length})',
                                    AppConstants.formatCurrency(totalSpent),
                                    AppColors.error,
                                  ),
                                  const Divider(
                                    height: 20,
                                    color: AppColors.border,
                                  ),
                                  _summaryRow(
                                    'Remaining Balance',
                                    remaining != null
                                        ? AppConstants.formatCurrency(remaining)
                                        : 'Upload salary to track',
                                    (remaining != null && remaining < 0)
                                        ? AppColors.error
                                        : AppColors.success,
                                    isBold: true,
                                  ),
                                  if (salaryAmount != null &&
                                      salaryAmount > 0) ...[
                                    const SizedBox(height: 12),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 8,
                                        backgroundColor:
                                            AppColors.surfaceVariant,
                                        color: progress >= 0.9
                                            ? AppColors.error
                                            : AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${(progress * 100).toStringAsFixed(1)}% of monthly salary spent',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 16),
                                  FilledButton.icon(
                                    onPressed: _isExportingPdf
                                        ? null
                                        : _downloadPdfStatement,
                                    icon: _isExportingPdf
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.picture_as_pdf_rounded,
                                          ),
                                    label: Text(
                                      _isExportingPdf
                                          ? 'Generating PDF...'
                                          : 'Download Monthly Statement (PDF)',
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.accent,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          Text(
                            'Transactions in ${AppConstants.formatCurrentMonthLabel(_selectedMonth)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (_monthlyExpenses.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Text(
                                'No expenses recorded for this month.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          else
                            ..._monthlyExpenses.map(
                              (expense) => ExpenseCard(
                                expense: expense,
                                showActions: false,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value,
    Color valueColor, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
