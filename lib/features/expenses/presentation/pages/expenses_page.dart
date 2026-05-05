import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/widgets/empty_state_card.dart';
import '../../../../shared/widgets/expense_tile.dart';
import '../cubit/expenses_cubit.dart';

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpensesCubit, ExpensesState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.errorMessage != null) {
          return Center(child: Text(state.errorMessage!));
        }

        if (state.expenses.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: EmptyStateCard(
              title: 'No expenses yet',
              message: 'Track spending by adding your first expense entry.',
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          itemBuilder: (_, index) =>
              ExpenseTile(expense: state.expenses[index]),
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemCount: state.expenses.length,
        );
      },
    );
  }
}
