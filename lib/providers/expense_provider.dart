import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense_model.dart';
import '../models/category_model.dart';

enum FilterType { daily, weekly, monthly, custom }

class ExpenseProvider with ChangeNotifier {
  final Box<Expense> _expenseBox = Hive.box<Expense>('expenses');

  FilterType _currentFilter = FilterType.monthly;
  DateTimeRange? _customDateRange;

  FilterType get currentFilter => _currentFilter;
  DateTimeRange? get customDateRange => _customDateRange;

  List<Expense> get allExpenses => _expenseBox.values.toList();

  List<Expense> get filteredExpenses {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    List<Expense> list = allExpenses;

    switch (_currentFilter) {
      case FilterType.daily:
        list = list
            .where(
              (e) =>
                  e.date.year == today.year &&
                  e.date.month == today.month &&
                  e.date.day == today.day,
            )
            .toList();
        break;
      case FilterType.weekly:
        final weekAgo = today.subtract(const Duration(days: 7));
        list = list
            .where(
              (e) =>
                  e.date.isAfter(weekAgo) || e.date.isAtSameMomentAs(weekAgo),
            )
            .toList();
        break;
      case FilterType.monthly:
        list = list
            .where(
              (e) => e.date.year == today.year && e.date.month == today.month,
            )
            .toList();
        break;
      case FilterType.custom:
        if (_customDateRange != null) {
          list = list
              .where(
                (e) =>
                    (e.date.isAfter(_customDateRange!.start) ||
                        e.date.isAtSameMomentAs(_customDateRange!.start)) &&
                    (e.date.isBefore(_customDateRange!.end) ||
                        e.date.isAtSameMomentAs(_customDateRange!.end)),
              )
              .toList();
        }
        break;
    }

    // Sort by date descending
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get totalExpense {
    return filteredExpenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  Map<Category, double> get categoryTotals {
    final totals = <Category, double>{};
    for (var expense in filteredExpenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0.0) + expense.amount;
    }
    return totals;
  }

  void setFilter(FilterType filter, {DateTimeRange? range}) {
    _currentFilter = filter;
    _customDateRange = range;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    await _expenseBox.add(expense);
    notifyListeners();
  }

  Future<void> updateExpense(int index, Expense expense) async {
    await _expenseBox.putAt(index, expense);
    notifyListeners();
  }

  Future<void> deleteExpense(Expense expense) async {
    await expense.delete();
    notifyListeners();
  }
}
