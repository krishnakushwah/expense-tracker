import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/category_icon_resolver.dart';
import '../../../../domain/services/expense_analytics.dart';

class CategoryBreakdownChart extends StatelessWidget {
  const CategoryBreakdownChart({required this.items, super.key});

  final List<CategoryBreakdown> items;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);
    final total = items.fold<double>(0, (sum, item) => sum + item.total);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(
              height: 220,
              child: items.isEmpty
                  ? const Center(child: Text('No monthly category data yet'))
                  : PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 46,
                        sections: items.map((item) {
                          final percentage = total == 0
                              ? 0.0
                              : item.total / total;
                          return PieChartSectionData(
                            value: item.total,
                            title: '${(percentage * 100).round()}%',
                            color: Color(item.category.colorValue),
                            radius: 70,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ),
            const SizedBox(height: 20),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(
                        item.category.colorValue,
                      ).withValues(alpha: 0.14),
                      child: Icon(
                        categoryIconForName(item.category.name),
                        color: Color(item.category.colorValue),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.category.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(currency.format(item.total)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
