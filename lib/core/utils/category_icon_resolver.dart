import 'package:flutter/material.dart';

IconData categoryIconForName(String name) {
  switch (name.toLowerCase()) {
    case 'personal':
      return Icons.person_rounded;
    case 'savings':
      return Icons.savings_rounded;
    case 'home allowance':
      return Icons.home_work_rounded;
    case 'medical':
      return Icons.local_hospital_rounded;
    case 'travel':
      return Icons.flight_takeoff_rounded;
    case 'food':
      return Icons.restaurant_rounded;
    case 'shopping':
      return Icons.shopping_bag_rounded;
    default:
      return Icons.category_rounded;
  }
}
