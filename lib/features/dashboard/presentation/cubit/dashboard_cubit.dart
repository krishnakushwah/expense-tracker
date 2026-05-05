import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/category.dart';
import '../../../../domain/entities/expense.dart';
import '../../../../domain/repositories/expense_repository.dart';
import '../../../../domain/services/expense_analytics.dart';

class DashboardState {
  const DashboardState({
    this.categories = const [],
    this.expenses = const [],
    this.insights,
    this.isLoading = true,
    this.errorMessage,
  });

  final List<Category> categories;
  final List<Expense> expenses;
  final ExpenseInsights? insights;
  final bool isLoading;
  final String? errorMessage;

  DashboardState copyWith({
    List<Category>? categories,
    List<Expense>? expenses,
    ExpenseInsights? insights,
    bool? isLoading,
    String? errorMessage,
  }) {
    return DashboardState(
      categories: categories ?? this.categories,
      expenses: expenses ?? this.expenses,
      insights: insights ?? this.insights,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository) : super(const DashboardState());

  final ExpenseRepository _repository;
  StreamSubscription<List<Category>>? _categoriesSubscription;
  StreamSubscription<List<Expense>>? _expensesSubscription;

  void start() {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    _categoriesSubscription = _repository.watchCategories().listen(
      (categories) {
        _emitUpdated(categories: categories);
      },
      onError: (Object error) {
        emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
      },
    );

    _expensesSubscription = _repository.watchExpenses().listen(
      (expenses) {
        _emitUpdated(expenses: expenses);
      },
      onError: (Object error) {
        emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
      },
    );
  }

  void _emitUpdated({List<Category>? categories, List<Expense>? expenses}) {
    final nextCategories = categories ?? state.categories;
    final nextExpenses = expenses ?? state.expenses;

    emit(
      state.copyWith(
        categories: nextCategories,
        expenses: nextExpenses,
        insights: ExpenseAnalytics.build(
          expenses: nextExpenses,
          categories: nextCategories,
        ),
        isLoading: false,
        errorMessage: null,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _categoriesSubscription?.cancel();
    await _expensesSubscription?.cancel();
    return super.close();
  }
}
