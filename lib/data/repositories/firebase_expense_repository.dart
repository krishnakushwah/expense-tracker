import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/default_categories.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';

class FirebaseExpenseRepository implements ExpenseRepository {
  FirebaseExpenseRepository({
    required FirebaseAuth auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Future<String> _userId() async {
    final user = _auth.currentUser ?? (await _auth.signInAnonymously()).user;
    if (user == null) {
      throw StateError('Anonymous authentication failed.');
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> _categoriesRef(String userId) {
    return _firestore.collection('users').doc(userId).collection('categories');
  }

  CollectionReference<Map<String, dynamic>> _expensesRef(String userId) {
    return _firestore.collection('users').doc(userId).collection('expenses');
  }

  @override
  Stream<List<Category>> watchCategories() async* {
    final userId = await _userId();
    yield* _categoriesRef(userId).snapshots().map((snapshot) {
      final customCategories = snapshot.docs
          .map((doc) => Category.fromMap(doc.id, doc.data()))
          .toList();
      return _mergeDefaultCategories(customCategories);
    });
  }

  @override
  Stream<List<Expense>> watchExpenses() async* {
    final userId = await _userId();
    yield* _expensesRef(userId).snapshots().map((snapshot) {
      final expenses =
          snapshot.docs.map((doc) {
            final data = doc.data();
            final createdAt = data['createdAt'];
            return Expense(
              id: doc.id,
              title: (data['title'] as String?) ?? 'Expense',
              amount: (data['amount'] as num?)?.toDouble() ?? 0,
              categoryId: (data['categoryId'] as String?) ?? personalCategoryId,
              createdAt: createdAt is Timestamp
                  ? createdAt.toDate()
                  : DateTime.tryParse(createdAt?.toString() ?? '') ??
                        DateTime.now(),
              note: data['note'] as String?,
            );
          }).toList()..sort(
            (left, right) => right.createdAt.compareTo(left.createdAt),
          );
      return expenses;
    });
  }

  @override
  Future<void> saveCategory(Category category) async {
    if (category.isDefault) {
      return;
    }

    final userId = await _userId();
    final collection = _categoriesRef(userId);
    final document = category.id.isEmpty
        ? collection.doc()
        : collection.doc(category.id);
    await document.set(
      category.copyWith(id: document.id, name: category.name.trim()).toMap(),
    );
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    if (defaultCategories.any((category) => category.id == categoryId)) {
      return;
    }

    final userId = await _userId();
    final batch = _firestore.batch();
    final categoryRef = _categoriesRef(userId).doc(categoryId);
    final expenseRefs = await _expensesRef(
      userId,
    ).where('categoryId', isEqualTo: categoryId).get();

    for (final document in expenseRefs.docs) {
      batch.update(document.reference, {'categoryId': personalCategoryId});
    }

    batch.delete(categoryRef);
    await batch.commit();
  }

  @override
  Future<void> saveExpense(Expense expense) async {
    final userId = await _userId();
    final collection = _expensesRef(userId);
    final document = expense.id.isEmpty
        ? collection.doc()
        : collection.doc(expense.id);
    await document.set({
      'title': expense.title.trim(),
      'amount': expense.amount,
      'categoryId': expense.categoryId,
      'createdAt': Timestamp.fromDate(expense.createdAt),
      'note': expense.note,
    });
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    final userId = await _userId();
    await _expensesRef(userId).doc(expenseId).delete();
  }

  List<Category> _mergeDefaultCategories(List<Category> customCategories) {
    final merged = <Category>[
      ...defaultCategories,
      ...customCategories.where((item) {
        return defaultCategories.every(
          (defaultItem) => defaultItem.id != item.id,
        );
      }),
    ];
    merged.sort((left, right) {
      if (left.isDefault != right.isDefault) {
        return left.isDefault ? -1 : 1;
      }
      return left.name.compareTo(right.name);
    });
    return merged;
  }
}
