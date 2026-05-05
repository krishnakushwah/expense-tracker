import '../../domain/entities/category.dart';

const String personalCategoryId = 'default-personal';
const String savingsCategoryId = 'default-savings';
const String homeAllowanceCategoryId = 'default-home-allowance';
const String medicalCategoryId = 'default-medical';

const List<Category> defaultCategories = [
  Category(
    id: personalCategoryId,
    name: 'Personal',
    colorValue: 0xFF2563EB,
    isDefault: true,
  ),
  Category(
    id: savingsCategoryId,
    name: 'Savings',
    colorValue: 0xFF0F766E,
    isDefault: true,
  ),
  Category(
    id: homeAllowanceCategoryId,
    name: 'Home Allowance',
    colorValue: 0xFFD97706,
    isDefault: true,
  ),
  Category(
    id: medicalCategoryId,
    name: 'Medical',
    colorValue: 0xFFDC2626,
    isDefault: true,
  ),
];
