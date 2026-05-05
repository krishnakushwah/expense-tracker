import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/expense.dart';
import '../../../../domain/repositories/expense_repository.dart';

class ExpensesState {
  const ExpensesState({
    this.expenses = const [],
    this.isLoading = true,
    this.errorMessage,
  });

  final List<Expense> expenses;
  final bool isLoading;
  final String? errorMessage;

  ExpensesState copyWith({
    List<Expense>? expenses,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ExpensesState(
      expenses: expenses ?? this.expenses,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class ExpensesCubit extends Cubit<ExpensesState> {
  ExpensesCubit(this._repository) : super(const ExpensesState());

  final ExpenseRepository _repository;
  StreamSubscription<List<Expense>>? _subscription;

  void start() {
    _subscription?.cancel();
    emit(state.copyWith(isLoading: true, errorMessage: null));
    _subscription = _repository.watchExpenses().listen(
      (expenses) {
        emit(
          state.copyWith(
            expenses: expenses,
            isLoading: false,
            errorMessage: null,
          ),
        );
      },
      onError: (Object error) {
        emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
      },
    );
  }

  Future<void> saveExpense(Expense expense) {
    return _repository.saveExpense(expense);
  }

  Future<void> deleteExpense(String expenseId) {
    return _repository.deleteExpense(expenseId);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
