import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_theme.dart';
import '../domain/repositories/expense_repository.dart';
import '../features/categories/presentation/cubit/categories_cubit.dart';
import '../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../features/expenses/presentation/cubit/expenses_cubit.dart';
import '../features/home/presentation/pages/home_shell.dart';

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({required this.repository, super.key});

  final ExpenseRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ExpenseRepository>.value(value: repository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CategoriesCubit(repository)..start()),
          BlocProvider(create: (_) => ExpensesCubit(repository)..start()),
          BlocProvider(create: (_) => DashboardCubit(repository)..start()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Expense Tracker Pro',
          theme: AppTheme.light(),
          home: const HomeShell(),
        ),
      ),
    );
  }
}
