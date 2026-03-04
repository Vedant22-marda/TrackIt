import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with SingleTickerProviderStateMixin {
  Category? _selectedCategory;
  late final AnimationController _pulseController;
  bool _rolloverApplied = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_rolloverApplied) return;
    _rolloverApplied = true;
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final expenses =
        Provider.of<ExpenseProvider>(context, listen: false).allExpenses;
    settings.applyMonthlySavingsRollover(expenses);
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);
    final now = DateTime.now();
    final all = expenseProvider.allExpenses;

    final thisMonthExpenses = all
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .toList();
    final thisMonthTotal = _sum(thisMonthExpenses);
    final budget = settings.monthlyBudget;
    final hasBudget = budget > 0;
    final remaining = hasBudget ? (budget - thisMonthTotal) : 0.0;
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final daysLeft = math.max(0, daysInMonth - now.day);
    final avgDailyLeft =
        hasBudget && daysLeft > 0 ? remaining / daysLeft : 0.0;

    final categoryTotals = _categoryTotals(thisMonthExpenses);
    final listExpenses = expenseProvider.filteredExpenses
        .where(
            (e) => _selectedCategory == null || e.category == _selectedCategory)
        .toList();
    final heatMapData = _monthlyHeatMap(thisMonthExpenses, now);

    return Scaffold(
      appBar: AppBar(
        title:
            Text('Good ${_greeting(now)}, ${settings.userProfile?.name ?? 'User'}'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          _buildHeroCard(
            context: context,
            hasBudget: hasBudget,
            remaining: remaining,
            avgDailyLeft: avgDailyLeft,
            daysLeft: daysLeft,
          ),
          const SizedBox(height: 16),
          _buildCategorySummary(context, categoryTotals),
          const SizedBox(height: 16),
          _buildMonthlyOverview(context, heatMapData),
          const SizedBox(height: 16),
          _buildSectionHeader(context, 'Recent Expenses'),
          const SizedBox(height: 10),
          ...listExpenses.map((e) => _buildExpenseTile(context, e)),
          if (listExpenses.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Center(child: Text('No matching expenses found.')),
            ),
        ],
      ),
      floatingActionButton: ScaleTransition(
        scale: Tween<double>(begin: 1, end: 1.06).animate(
          CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
        ),
        child: GestureDetector(
          onTap: () => _showAddExpenseDialog(context),
          child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard({
    required BuildContext context,
    required bool hasBudget,
    required double remaining,
    required double avgDailyLeft,
    required int daysLeft,
  }) {
    final primary = Theme.of(context).colorScheme.primary;
    final secondary = Theme.of(context).colorScheme.secondary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [primary, secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!hasBudget) ...[
            const Text(
              'Set Monthly Amount',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Set it once. You can edit later from Settings.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _showSetBudgetDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: primary,
              ),
              child: const Text('Set Monthly Amount'),
            ),
          ] else ...[
            const Text(
              'Amount Remaining',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              '\u20B9${remaining.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Average amount left to spend daily',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 3),
            Text(
              daysLeft <= 0 ? '\u20B90.00' : '\u20B9${avgDailyLeft.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategorySummary(
    BuildContext context,
    Map<Category, double> categoryTotals,
  ) {
    final sorted = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Category Summary'),
        const SizedBox(height: 10),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (_, i) {
              final item = sorted[i];
              final selected = _selectedCategory == item.key;
              return InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () {
                  setState(() {
                    _selectedCategory =
                        _selectedCategory == item.key ? null : item.key;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    color: _categoryColor(item.key).withValues(
                      alpha: selected ? 0.30 : 0.15,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getCategoryIcon(item.key),
                            size: 16,
                            color: _categoryColor(item.key),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.key.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '\u20B9${item.value.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              );
            },
            separatorBuilder: (_, index) => const SizedBox(width: 10),
            itemCount: sorted.length,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlyOverview(BuildContext context, List<double> dayTotals) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'Monthly Overview'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(dayTotals.length, (i) {
              final value = dayTotals[i];
              final isHigh = value > 350;
              return Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: value <= 0
                      ? Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.05)
                      : isHigh
                          ? Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.85)
                          : Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Row(
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const Spacer(),
        if (title == 'Recent Expenses' && _selectedCategory != null)
          TextButton(
            onPressed: () => setState(() => _selectedCategory = null),
            child: const Text('Clear filter'),
          ),
      ],
    );
  }

  Widget _buildExpenseTile(BuildContext context, Expense expense) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _categoryColor(expense.category).withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getCategoryIcon(expense.category),
              color: _categoryColor(expense.category),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.note?.trim().isNotEmpty == true
                      ? expense.note!.trim()
                      : expense.category.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${DateFormat('dd MMM').format(expense.date)} - ${expense.category.name}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showDeleteExpenseDialog(context, expense),
            icon: const Icon(Icons.delete_outline_rounded),
            color: Colors.redAccent,
            tooltip: 'Delete',
          ),
          Text(
            '\u20B9${expense.amount.toStringAsFixed(0)}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ],
      ),
    );
  }

  List<double> _monthlyHeatMap(List<Expense> expenses, DateTime now) {
    final days = DateUtils.getDaysInMonth(now.year, now.month);
    final values = List<double>.filled(days, 0);
    for (final e in expenses) {
      values[e.date.day - 1] += e.amount;
    }
    return values;
  }

  Map<Category, double> _categoryTotals(List<Expense> items) {
    final map = <Category, double>{};
    for (final e in items) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  double _sum(List<Expense> items) =>
      items.fold<double>(0, (sum, e) => sum + e.amount);

  String _greeting(DateTime dt) {
    final h = dt.hour;
    if (h < 12) return 'Morning';
    if (h < 17) return 'Afternoon';
    return 'Evening';
  }

  Color _categoryColor(Category category) {
    switch (category) {
      case Category.food:
        return const Color(0xFFEF4444);
      case Category.travel:
        return const Color(0xFF3B82F6);
      case Category.bills:
        return const Color(0xFFF59E0B);
      case Category.shopping:
        return const Color(0xFF8B5CF6);
      case Category.entertainment:
        return const Color(0xFF06B6D4);
      case Category.health:
        return const Color(0xFF10B981);
      case Category.others:
        return const Color(0xFF64748B);
    }
  }

  IconData _getCategoryIcon(Category category) {
    switch (category) {
      case Category.food:
        return Icons.restaurant_rounded;
      case Category.travel:
        return Icons.directions_car_filled_rounded;
      case Category.bills:
        return Icons.receipt_long_rounded;
      case Category.shopping:
        return Icons.shopping_bag_rounded;
      case Category.entertainment:
        return Icons.movie_rounded;
      case Category.health:
        return Icons.health_and_safety_rounded;
      case Category.others:
        return Icons.more_horiz_rounded;
    }
  }

  void _showAddExpenseDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const AddExpenseSheet(),
    );
  }

  void _showSetBudgetDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Monthly Amount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            prefixText: '\u20B9',
            hintText: 'Enter monthly amount',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final value = double.tryParse(controller.text);
              if (value == null || value <= 0) return;
              await Provider.of<SettingsProvider>(
                context,
                listen: false,
              ).setMonthlyBudget(value);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteExpenseDialog(BuildContext context, Expense expense) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense?'),
        content: const Text('This expense will be removed permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await Provider.of<ExpenseProvider>(
                context,
                listen: false,
              ).deleteExpense(expense);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key});

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  Category _selectedCategory = Category.food;
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Add Expense',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: '\u20B9',
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Category>(
            initialValue: _selectedCategory,
            items: Category.values
                .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                .toList(),
            onChanged: (val) => setState(() => _selectedCategory = val!),
            decoration: const InputDecoration(labelText: 'Category'),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_rounded),
            title: const Text('Transaction Date'),
            subtitle: Text(DateFormat('EEEE, dd MMM yyyy').format(_selectedDate)),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (picked != null) setState(() => _selectedDate = picked);
            },
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              labelText: 'Note',
              hintText: 'e.g. Zomato',
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(_amountController.text);
                if (amount == null) return;

                HapticFeedback.lightImpact();

                final expense = Expense(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  amount: amount,
                  category: _selectedCategory,
                  date: _selectedDate,
                  note: _noteController.text,
                );

                await Provider.of<ExpenseProvider>(
                  context,
                  listen: false,
                ).addExpense(expense);

                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Save Expense'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
