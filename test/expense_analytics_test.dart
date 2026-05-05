import 'package:expenset_tracker/core/constants/default_categories.dart';
import 'package:expenset_tracker/domain/entities/expense.dart';
import 'package:expenset_tracker/domain/services/expense_analytics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('builds monthly and daily insights from expenses', () {
    final now = DateTime(2026, 4, 24);
    final insights = ExpenseAnalytics.build(
      categories: defaultCategories,
      now: now,
      expenses: [
        Expense(
          id: '1',
          title: 'Medicine',
          amount: 500,
          categoryId: medicalCategoryId,
          createdAt: now,
        ),
        Expense(
          id: '2',
          title: 'Savings transfer',
          amount: 1500,
          categoryId: savingsCategoryId,
          createdAt: now.subtract(const Duration(days: 2)),
        ),
        Expense(
          id: '3',
          title: 'Food',
          amount: 750,
          categoryId: personalCategoryId,
          createdAt: now.subtract(const Duration(days: 40)),
        ),
      ],
    );

    expect(insights.todayTotal, 500);
    expect(insights.monthTotal, 2000);
    expect(insights.topCategoryName, 'Savings');
    expect(insights.recentExpenses.length, 3);
    expect(insights.weeklyTotals.length, 7);
    expect(insights.monthlyTotals.length, 6);
  });
}
