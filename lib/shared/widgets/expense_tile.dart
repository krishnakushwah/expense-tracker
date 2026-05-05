import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/utils/category_icon_resolver.dart';
import '../../domain/entities/expense.dart';
import '../../features/categories/presentation/cubit/categories_cubit.dart';
import '../../features/expenses/presentation/cubit/expenses_cubit.dart';
import '../../features/expenses/presentation/widgets/expense_editor_sheet.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({required this.expense, super.key});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesCubit>().state.categories;
    final category = categories
        .where((item) => item.id == expense.categoryId)
        .firstOrNull;
    final currency = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        leading: CircleAvatar(
          backgroundColor: Color(
            (category?.colorValue ?? 0xFF2563EB),
          ).withValues(alpha: 0.12),
          child: Icon(
            categoryIconForName(category?.name ?? 'Expense'),
            color: Color(category?.colorValue ?? 0xFF2563EB),
          ),
        ),
        title: Text(expense.title),
        subtitle: Text(
          '${category?.name ?? 'Uncategorized'} • ${DateFormat.yMMMd().format(expense.createdAt)}',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'edit') {
              await ExpenseEditorSheet.show(context, expense: expense);
            } else {
              await context.read<ExpensesCubit>().deleteExpense(expense.id);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              enabled: false,
              child: Text(
                currency.format(expense.amount),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
