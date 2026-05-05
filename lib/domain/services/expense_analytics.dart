import 'package:intl/intl.dart';

import '../entities/category.dart';
import '../entities/expense.dart';

class ExpenseInsights {
  const ExpenseInsights({
    required this.todayTotal,
    required this.monthTotal,
    required this.averageDailySpend,
    required this.topCategoryName,
    required this.topCategoryTotal,
    required this.weeklyTotals,
    required this.monthlyTotals,
    required this.categoryTotals,
    required this.recentExpenses,
  });

  final double todayTotal;
  final double monthTotal;
  final double averageDailySpend;
  final String topCategoryName;
  final double topCategoryTotal;
  final List<ChartBucket> weeklyTotals;
  final List<ChartBucket> monthlyTotals;
  final List<CategoryBreakdown> categoryTotals;
  final List<Expense> recentExpenses;
}

class ChartBucket {
  const ChartBucket({required this.label, required this.value});

  final String label;
  final double value;
}

class CategoryBreakdown {
  const CategoryBreakdown({required this.category, required this.total});

  final Category category;
  final double total;
}

class ExpenseAnalytics {
  static ExpenseInsights build({
    required List<Expense> expenses,
    required List<Category> categories,
    DateTime? now,
  }) {
    final anchor = now ?? DateTime.now();
    final categoryById = {
      for (final category in categories) category.id: category,
    };

    final todayExpenses = expenses.where((expense) {
      return _isSameDay(expense.createdAt, anchor);
    }).toList();

    final monthExpenses = expenses.where((expense) {
      return expense.createdAt.year == anchor.year &&
          expense.createdAt.month == anchor.month;
    }).toList();

    final todayTotal = _sum(todayExpenses);
    final monthTotal = _sum(monthExpenses);

    final groupedByCategory = <String, double>{};
    for (final expense in monthExpenses) {
      groupedByCategory.update(
        expense.categoryId,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    final sortedCategories = groupedByCategory.entries.toList()
      ..sort((left, right) => right.value.compareTo(left.value));

    final topCategory = sortedCategories.isEmpty
        ? null
        : categoryById[sortedCategories.first.key];

    final categoryTotals = sortedCategories
        .map((entry) {
          final category = categoryById[entry.key];
          if (category == null) {
            return null;
          }
          return CategoryBreakdown(category: category, total: entry.value);
        })
        .whereType<CategoryBreakdown>()
        .toList();

    final weeklyTotals = List.generate(7, (index) {
      final day = anchor.subtract(Duration(days: 6 - index));
      final total = expenses
          .where((expense) => _isSameDay(expense.createdAt, day))
          .fold<double>(0, (sum, expense) => sum + expense.amount);
      return ChartBucket(label: DateFormat.E().format(day), value: total);
    });

    final monthlyTotals = List.generate(6, (index) {
      final month = DateTime(anchor.year, anchor.month - (5 - index));
      final total = expenses
          .where(
            (expense) =>
                expense.createdAt.year == month.year &&
                expense.createdAt.month == month.month,
          )
          .fold<double>(0, (sum, expense) => sum + expense.amount);
      return ChartBucket(label: DateFormat.MMM().format(month), value: total);
    });

    final recentExpenses = [...expenses]
      ..sort((left, right) => right.createdAt.compareTo(left.createdAt));

    final daysElapsed = anchor.day.clamp(1, 31);
    return ExpenseInsights(
      todayTotal: todayTotal,
      monthTotal: monthTotal,
      averageDailySpend: monthTotal / daysElapsed,
      topCategoryName: topCategory?.name ?? 'No data',
      topCategoryTotal: sortedCategories.isEmpty
          ? 0
          : sortedCategories.first.value,
      weeklyTotals: weeklyTotals,
      monthlyTotals: monthlyTotals,
      categoryTotals: categoryTotals,
      recentExpenses: recentExpenses.take(5).toList(),
    );
  }

  static double _sum(List<Expense> expenses) {
    return expenses.fold<double>(0, (sum, expense) => sum + expense.amount);
  }

  static bool _isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}
