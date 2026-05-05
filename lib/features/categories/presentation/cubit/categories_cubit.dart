import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/category.dart';
import '../../../../domain/repositories/expense_repository.dart';

class CategoriesState {
  const CategoriesState({
    this.categories = const [],
    this.isLoading = true,
    this.errorMessage,
  });

  final List<Category> categories;
  final bool isLoading;
  final String? errorMessage;

  CategoriesState copyWith({
    List<Category>? categories,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CategoriesState(
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._repository) : super(const CategoriesState());

  final ExpenseRepository _repository;
  StreamSubscription<List<Category>>? _subscription;

  void start() {
    _subscription?.cancel();
    emit(state.copyWith(isLoading: true, errorMessage: null));
    _subscription = _repository.watchCategories().listen(
      (categories) {
        emit(
          state.copyWith(
            categories: categories,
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

  Future<void> saveCategory(Category category) {
    return _repository.saveCategory(category);
  }

  Future<void> deleteCategory(String categoryId) {
    return _repository.deleteCategory(categoryId);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
