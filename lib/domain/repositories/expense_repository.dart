import '../entities/category.dart';
import '../entities/expense.dart';

abstract class ExpenseRepository {
  Stream<List<Category>> watchCategories();
  Stream<List<Expense>> watchExpenses();

  Future<void> saveCategory(Category category);
  Future<void> deleteCategory(String categoryId);

  Future<void> saveExpense(Expense expense);
  Future<void> deleteExpense(String expenseId);
}
