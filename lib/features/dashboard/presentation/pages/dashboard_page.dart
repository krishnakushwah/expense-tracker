import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/empty_state_card.dart';
import '../../../../shared/widgets/expense_tile.dart';
import '../../../../shared/widgets/summary_card.dart';
import '../../../expenses/presentation/widgets/expense_editor_sheet.dart';
import '../cubit/dashboard_cubit.dart';
import '../widgets/category_breakdown_chart.dart';
import '../widgets/spending_bar_chart.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.errorMessage != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(state.errorMessage!),
            ),
          );
        }

        final insights = state.insights;
        if (insights == null) {
          return const EmptyStateCard(
            title: 'No analytics yet',
            message: 'Add expenses to see trends, summaries, and breakdowns.',
          );
        }

        final currency = NumberFormat.currency(
          symbol: 'Rs. ',
          decimalDigits: 0,
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: const LinearGradient(
                  colors: [Color(0xFF143C3C), Color(0xFF1F5A5A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('MMMM yyyy').format(DateTime.now()),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Stay in control of every rupee.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Today: ${currency.format(insights.todayTotal)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Monthly spend',
                    value: currency.format(insights.monthTotal),
                    subtitle: 'Current month total',
                    accentColor: const Color(0xFF143C3C),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Daily average',
                    value: currency.format(insights.averageDailySpend),
                    subtitle: 'Average per day',
                    accentColor: const Color(0xFFD97706),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SummaryCard(
              title: 'Top category',
              value: insights.topCategoryName,
              subtitle: currency.format(insights.topCategoryTotal),
              accentColor: const Color(0xFF7C3AED),
            ),
            const SizedBox(height: 24),
            const Text('Weekly trend'),
            const SizedBox(height: 12),
            SpendingBarChart(
              title: 'Last 7 days',
              buckets: insights.weeklyTotals,
            ),
            const SizedBox(height: 24),
            const Text('Category breakdown'),
            const SizedBox(height: 12),
            CategoryBreakdownChart(items: insights.categoryTotals),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent expenses',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => ExpenseEditorSheet.show(context),
                  child: const Text('Add new'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (insights.recentExpenses.isEmpty)
              const EmptyStateCard(
                title: 'No expenses recorded',
                message: 'Start by adding your first expense entry.',
              )
            else
              ...insights.recentExpenses.map(
                (expense) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ExpenseTile(expense: expense),
                ),
              ),
          ],
        );
      },
    );
  }
}
