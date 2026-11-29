import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/expense.dart';
import '../models/monthly_salary.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../widgets/expense_card.dart';
import '../widgets/summary_card.dart';
import 'edit_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  final int refreshVersion;
  final VoidCallback onAddExpenseTap;
  final VoidCallback onViewAllTap;
  final VoidCallback onStatementsTap;
  final VoidCallback onDataChanged;
  final DatabaseHelper? databaseHelper;

  const HomeScreen({
    super.key,
    required this.refreshVersion,
    required this.onAddExpenseTap,
    required this.onViewAllTap,
    required this.onStatementsTap,
    required this.onDataChanged,
    this.databaseHelper,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _totalSpending = 0.0;
  double _currentMonthSpending = 0.0;
  int _expenseCount = 0;
  MonthlySalary? _currentMonthSalary;
  List<Expense> _recentExpenses = [];
  bool _isLoading = true;
  String? _errorMessage;

  DatabaseHelper get _db => widget.databaseHelper ?? DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshVersion != widget.refreshVersion) {
      _loadDashboardData();
    }
  }

  Future<void> _loadDashboardData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final currentMonthKey = AppConstants.formatMonthKey(DateTime.now());
      final results = await Future.wait<dynamic>([
        _db.getTotalSpending(),
        _db.getCurrentMonthSpending(),
        _db.getExpenseCount(),
        _db.getRecentExpenses(limit: 5),
        _db.getMonthlySalary(currentMonthKey),
      ]);

      if (!mounted) return;
      setState(() {
        _totalSpending = results[0] as double;
        _currentMonthSpending = results[1] as double;
        _expenseCount = results[2] as int;
        _recentExpenses = results[3] as List<Expense>;
        _currentMonthSalary = results[4] as MonthlySalary?;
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
        _errorMessage = 'Unable to load dashboard data. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _editExpense(Expense expense) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditExpenseScreen(
          expense: expense,
          databaseHelper: widget.databaseHelper,
        ),
      ),
    );
    if (updated == true && mounted) {
      widget.onDataChanged();
      await _loadDashboardData();
    }
  }

  Future<void> _confirmAndDeleteExpense(Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Expense'),
          content: Text(
            'Are you sure you want to delete "${expense.title}" '
            '(${AppConstants.formatCurrency(expense.amount)})?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    if (expense.id == null) {
      _showSnackBar('Unable to delete this expense record.', isError: true);
      return;
    }

    try {
      final deletedRows = await _db.deleteExpense(expense.id!);
      if (!mounted) return;

      if (deletedRows == 0) {
        _showSnackBar(
          'Expense not found. It may have already been deleted.',
          isError: true,
        );
      } else {
        _showSnackBar('Expense deleted successfully.');
      }

      widget.onDataChanged();
      await _loadDashboardData();
    } on ExpenseDatabaseException catch (e) {
      if (!mounted) return;
      _showSnackBar(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Unable to delete expense. Please try again.',
        isError: true,
      );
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
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConstants.appName),
            Text(
              AppConstants.appSubtitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(0xCCFFFFFF),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loadDashboardData,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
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
                onPressed: _loadDashboardData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SummaryCard(
              title: 'Total Spending',
              value: AppConstants.formatCurrency(_totalSpending),
              subtitle: 'All recorded expenses stored offline',
              icon: Icons.account_balance_wallet_rounded,
              isPrimary: true,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'This Month',
                    value: AppConstants.formatCurrency(_currentMonthSpending),
                    subtitle: AppConstants.formatCurrentMonthLabel(),
                    icon: Icons.calendar_month_rounded,
                    iconColor: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Expenses',
                    value: '$_expenseCount',
                    subtitle: _expenseCount == 1 ? 'Recorded item' : 'Recorded items',
                    icon: Icons.receipt_rounded,
                    iconColor: AppColors.primaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.account_balance_rounded,
                        color: AppColors.success,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _currentMonthSalary != null
                                ? 'Salary: ${AppConstants.formatCurrency(_currentMonthSalary!.amount)}'
                                : 'Monthly Salary Not Set',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _currentMonthSalary != null
                                ? 'Remaining: ${AppConstants.formatCurrency(_currentMonthSalary!.amount - _currentMonthSpending)}'
                                : 'Upload salary & download PDF statements',
                            style: TextStyle(
                              fontSize: 12,
                              color: (_currentMonthSalary != null &&
                                      _currentMonthSalary!.amount -
                                              _currentMonthSpending <
                                          0)
                                  ? AppColors.error
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onStatementsTap,
                      child: Text(
                        _currentMonthSalary != null ? 'PDF / Edit' : 'Upload',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: widget.onAddExpenseTap,
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: const Text('Add New Expense'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Transactions',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: widget.onViewAllTap,
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_recentExpenses.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 40,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'No recent expenses',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tap "Add New Expense" above to record your first transaction.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              )
            else
              ..._recentExpenses.map(
                (expense) => ExpenseCard(
                  expense: expense,
                  onEdit: () => _editExpense(expense),
                  onDelete: () => _confirmAndDeleteExpense(expense),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
