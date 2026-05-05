import 'package:flutter/material.dart';

import '../../../categories/presentation/pages/categories_page.dart';
import '../../../categories/presentation/widgets/category_editor_sheet.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../../../expenses/presentation/pages/expenses_page.dart';
import '../../../expenses/presentation/widgets/expense_editor_sheet.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  static const _titles = ['Financial Overview', 'Expenses', 'Categories'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(title: Text(_titles[_currentIndex])),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF7F4EE), Color(0xFFEDE7DB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: IndexedStack(
          index: _currentIndex,
          children: const [DashboardPage(), ExpensesPage(), CategoriesPage()],
        ),
      ),
      floatingActionButton: _buildFab(context),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'Expenses',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_rounded),
            label: 'Categories',
          ),
        ],
      ),
    );
  }

  Widget? _buildFab(BuildContext context) {
    if (_currentIndex == 0) {
      return null;
    }

    return FloatingActionButton.extended(
      onPressed: () {
        if (_currentIndex == 1) {
          ExpenseEditorSheet.show(context);
        } else {
          CategoryEditorSheet.show(context);
        }
      },
      icon: const Icon(Icons.add_rounded),
      label: Text(_currentIndex == 1 ? 'New Expense' : 'New Category'),
    );
  }
}
