import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/repositories/firebase_expense_repository.dart';
import '../data/repositories/local_expense_repository.dart';
import '../domain/repositories/expense_repository.dart';
import 'expense_tracker_app.dart';

Future<Widget> bootstrap() async {
  final repository = await _buildRepository();
  return ExpenseTrackerApp(repository: repository);
}

Future<ExpenseRepository> _buildRepository() async {
  try {
    await Firebase.initializeApp();

    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }

    return FirebaseExpenseRepository(auth: auth);
  } catch (error, stackTrace) {
    debugPrint('Firebase bootstrap failed. Falling back to local repository.');
    debugPrint('$error');
    debugPrintStack(stackTrace: stackTrace);
    return LocalExpenseRepository.seeded();
  }
}
