import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../attendance/view/attendance_screen.dart';
import '../expenses/view/expense_screen.dart';
import '../leave/view/leave_screen.dart';
import '../task/view/task_screen.dart';
import 'home_screen.dart';
import 'widgets/bottom_nav.dart';

// Provider to hold the active tab index
final navIndexProvider = StateProvider<int>((ref) => 0);

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  static const _screens = [
    HomeScreen(),
    AttendanceScreen(),
    TasksScreen(),
    ExpenseSummaryScreen(),
    LeaveScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navIndexProvider);

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavbar(),
    );
  }
}