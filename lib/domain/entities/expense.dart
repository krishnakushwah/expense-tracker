import 'package:flutter/foundation.dart';

@immutable
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.createdAt,
    this.note,
  });

  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final DateTime createdAt;
  final String? note;

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    String? categoryId,
    DateTime? createdAt,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'title': title,
      'amount': amount,
      'categoryId': categoryId,
      'createdAt': createdAt.toIso8601String(),
      'note': note,
    };
  }

  factory Expense.fromMap(String id, Map<String, dynamic> map) {
    final createdAt = map['createdAt'];
    return Expense(
      id: id,
      title: (map['title'] as String?) ?? 'Expense',
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      categoryId: (map['categoryId'] as String?) ?? '',
      createdAt: createdAt is DateTime
          ? createdAt
          : DateTime.tryParse(createdAt?.toString() ?? '') ?? DateTime.now(),
      note: map['note'] as String?,
    );
  }
}
