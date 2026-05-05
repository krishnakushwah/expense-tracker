import 'package:bottom_bar/bottom_bar.dart';
import 'package:expenset_tracker/app/modules/budget/views/budget_view.dart';
import 'package:expenset_tracker/app/modules/home/views/home_view.dart';
import 'package:expenset_tracker/app/modules/setting/views/setting_view.dart';
import 'package:expenset_tracker/app/modules/transaction/views/transaction_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/bottom_bar_controller.dart';

class BottomBarView extends GetView<BottomBarController> {
  const BottomBarView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: PageView(
        controller: controller.pageController,
        onPageChanged: (index) => controller.selectedIndex.value = index,
        children: const [
          HomeView(),
          TransactionView(),
          BudgetView(),
          SettingView(),

        ],
      ),
      bottomNavigationBar: Obx(
        () => SafeArea(
          top: false,
          child: BottomBar(
            selectedIndex: controller.selectedIndex.value,
            backgroundColor: colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            itemPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            onTap: controller.changeTab,
            items: [
              BottomBarItem(
                icon: const Icon(Icons.dashboard_rounded),
                inactiveIcon: const Icon(Icons.dashboard_outlined),
                title: const Text('Home'),
                activeColor: colorScheme.primary,
              ),
              BottomBarItem(
                icon: const Icon(Icons.receipt_long_rounded),
                inactiveIcon: const Icon(Icons.receipt_long_outlined),
                title: const Text('Entries'),
                activeColor: Colors.teal,
              ),
              BottomBarItem(
                icon: const Icon(Icons.account_balance_wallet_rounded),
                inactiveIcon: const Icon(Icons.account_balance_wallet_outlined),
                title: const Text('Budget'),
                activeColor: Colors.deepOrange,
              ),
              BottomBarItem(
                icon: const Icon(Icons.settings_rounded),
                inactiveIcon: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
                activeColor: Colors.indigo,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

