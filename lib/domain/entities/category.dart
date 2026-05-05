import 'package:flutter/foundation.dart';

@immutable
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.colorValue,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final int colorValue;
  final bool isDefault;

  Category copyWith({
    String? id,
    String? name,
    int? colorValue,
    bool? isDefault,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, Object?> toMap() {
    return {'name': name, 'colorValue': colorValue, 'isDefault': isDefault};
  }

  factory Category.fromMap(String id, Map<String, dynamic> map) {
    return Category(
      id: id,
      name: (map['name'] as String?) ?? 'Untitled',
      colorValue: (map['colorValue'] as num?)?.toInt() ?? 0xFF2563EB,
      isDefault: (map['isDefault'] as bool?) ?? false,
    );
  }
}

const categoryEditorColors = <int>[
  0xFF2563EB,
  0xFF7C3AED,
  0xFFDC2626,
  0xFFD97706,
  0xFF0F766E,
  0xFF1D4ED8,
  0xFFDB2777,
  0xFF4F46E5,
];
