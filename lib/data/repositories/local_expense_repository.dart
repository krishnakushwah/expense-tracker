import 'dart:async';

import '../../core/constants/default_categories.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';

class LocalExpenseRepository implements ExpenseRepository {
  LocalExpenseRepository({List<Category>? categories, List<Expense>? expenses})
    : _categories = categories ?? [...defaultCategories],
      _expenses = expenses ?? [] {
    _emit();
  }

  factory LocalExpenseRepository.seeded() {
    final now = DateTime.now();
    return LocalExpenseRepository(
      categories: [
        ...defaultCategories,
        const Category(
          id: 'custom-travel',
          name: 'Travel',
          colorValue: 0xFF7C3AED,
        ),
      ],
      expenses: [
        Expense(
          id: 'expense-1',
          title: 'Groceries',
          amount: 1850,
          categoryId: homeAllowanceCategoryId,
          createdAt: now.subtract(const Duration(days: 1)),
          note: 'Weekly restock',
        ),
        Expense(
          id: 'expense-2',
          title: 'Doctor visit',
          amount: 1200,
          categoryId: medicalCategoryId,
          createdAt: now.subtract(const Duration(days: 2)),
        ),
        Expense(
          id: 'expense-3',
          title: 'Emergency fund',
          amount: 3000,
          categoryId: savingsCategoryId,
          createdAt: now.subtract(const Duration(days: 4)),
        ),
        Expense(
          id: 'expense-4',
          title: 'Cab fare',
          amount: 420,
          categoryId: 'custom-travel',
          createdAt: now,
        ),
      ],
    );
  }

  final StreamController<List<Category>> _categoryController =
      StreamController<List<Category>>.broadcast();
  final StreamController<List<Expense>> _expenseController =
      StreamController<List<Expense>>.broadcast();

  List<Category> _categories;
  List<Expense> _expenses;

  @override
  Stream<List<Category>> watchCategories() async* {
    yield _sortedCategories();
    yield* _categoryController.stream;
  }

  @override
  Stream<List<Expense>> watchExpenses() async* {
    yield _sortedExpenses();
    yield* _expenseController.stream;
  }

  @override
  Future<void> saveCategory(Category category) async {
    final normalizedName = category.name.trim();
    if (normalizedName.isEmpty) {
      return;
    }

    final categoryId = category.id.isEmpty
        ? 'category-${DateTime.now().microsecondsSinceEpoch}'
        : category.id;

    final updated = category.copyWith(id: categoryId, name: normalizedName);
    final index = _categories.indexWhere((item) => item.id == updated.id);

    if (index == -1) {
      _categories = [..._categories, updated];
    } else {
      _categories = [..._categories]..[index] = updated;
    }

    _emit();
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    final category = _categories
        .where((item) => item.id == categoryId)
        .firstOrNull;
    if (category == null || category.isDefault) {
      return;
    }

    _categories = _categories.where((item) => item.id != categoryId).toList();
    _expenses = _expenses
        .map(
          (expense) => expense.categoryId == categoryId
              ? expense.copyWith(categoryId: personalCategoryId)
              : expense,
        )
        .toList();

    _emit();
  }

  @override
  Future<void> saveExpense(Expense expense) async {
    final expenseId = expense.id.isEmpty
        ? 'expense-${DateTime.now().microsecondsSinceEpoch}'
        : expense.id;

    final updated = expense.copyWith(
      id: expenseId,
      title: expense.title.trim(),
    );
    final index = _expenses.indexWhere((item) => item.id == updated.id);

    if (index == -1) {
      _expenses = [..._expenses, updated];
    } else {
      _expenses = [..._expenses]..[index] = updated;
    }

    _emit();
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    _expenses = _expenses.where((item) => item.id != expenseId).toList();
    _emit();
  }

  void _emit() {
    _categoryController.add(_sortedCategories());
    _expenseController.add(_sortedExpenses());
  }

  List<Category> _sortedCategories() {
    return [..._categories]..sort((left, right) {
      if (left.isDefault != right.isDefault) {
        return left.isDefault ? -1 : 1;
      }
      return left.name.compareTo(right.name);
    });
  }

  List<Expense> _sortedExpenses() {
    return [..._expenses]
      ..sort((left, right) => right.createdAt.compareTo(left.createdAt));
  }
}
