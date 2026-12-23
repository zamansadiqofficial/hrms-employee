// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hrms_employeeside/core/theme/app_colors.dart';
import '../provider/expense_provider.dart';
import '../widgets/expense_header.dart';
import 'submit_expense_screen.dart';

class ExpenseSummaryScreen extends ConsumerStatefulWidget {
  const ExpenseSummaryScreen({super.key});

  @override
  ConsumerState<ExpenseSummaryScreen> createState() =>
      _ExpenseSummaryScreenState();
}

class _ExpenseSummaryScreenState extends ConsumerState<ExpenseSummaryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(expensesProvider.notifier).fetchAll();
    });
  }

  Color get _purple => const Color(0xFF6C5DD3);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expensesProvider);
    final selectedTab = ref.watch(selectedExpenseTabProvider);
    final tabLists = [state.review, state.approved, state.rejected];
    final visible = tabLists[selectedTab];

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: RefreshIndicator(
        onRefresh: () => ref.read(expensesProvider.notifier).fetchAll(),
        child: CustomScrollView(
          slivers: [
            // ---- Purple header + Stat Card stacked over it ----
            SliverToBoxAdapter(
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  // 1. Purple Header Background
                  ExpenseHeader(),
                  // 2. Stat Card overlapping from the bottom
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: -110,
                    child: Card(
                      elevation: 1,
                      shadowColor: Colors.white,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Expense',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'Period 1 Jan 2026 - 30 Dec 2026',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _StatColumn(
                                  icon: Icons.attach_money,
                                  iconColor: _purple,
                                  label: 'Total',
                                  value: state.totalAmount,
                                ),
                                SizedBox(width: 8),
                                _StatColumn(
                                  icon: Icons.circle,
                                  iconColor: Colors.orange,
                                  label: 'Review',
                                  value: state.reviewAmount,
                                ),
                                SizedBox(width: 8),
                                _StatColumn(
                                  icon: Icons.circle,
                                  iconColor: Colors.green,
                                  label: 'Approved',
                                  value: state.approvedAmount,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Spacing after header overlap
            const SliverToBoxAdapter(child: SizedBox(height: 120)),

            // ---- Tabs ----
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Row(
                  children: [
                    _TabChip(
                      label: 'Review',
                      count: state.review.length,
                      selected: selectedTab == 0,
                      color: _purple,
                      onTap: () =>
                          ref.read(selectedExpenseTabProvider.notifier).state =
                              0,
                    ),
                    const SizedBox(width: 8),
                    _TabChip(
                      label: 'Approved',
                      count: state.approved.length,
                      selected: selectedTab == 1,
                      color: _purple,
                      onTap: () =>
                          ref.read(selectedExpenseTabProvider.notifier).state =
                              1,
                    ),
                    const SizedBox(width: 8),
                    _TabChip(
                      label: 'Rejected',
                      count: state.rejected.length,
                      selected: selectedTab == 2,
                      color: _purple,
                      onTap: () =>
                          ref.read(selectedExpenseTabProvider.notifier).state =
                              2,
                    ),
                  ],
                ),
              ),
            ),

            // ---- Expense list ----
            if (visible.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(child: Text('No expenses here yet.')),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) =>
                        _ExpenseCard(expense: visible[index], purple: _purple),
                    childCount: visible.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _purple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const SubmitExpenseScreen(),
                ),
              );
              ref.read(expensesProvider.notifier).fetchAll();
            },
            child: const Text('Submit Expense', style: TextStyle(fontSize: 16)),
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final Color iconColor;
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.backsurface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: iconColor),
                const SizedBox(width: 4),
                Text(label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '\$${value.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  final String label;
  final int count;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                CircleAvatar(
                  radius: 9,
                  backgroundColor: selected
                      ? Colors.white.withOpacity(0.3)
                      : color.withOpacity(0.15),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 10,
                      color: selected ? Colors.white : color,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({required this.expense, required this.purple});
  final ExpenseItem expense;
  final Color purple;

  String _formatDate(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return iso;
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long_outlined, size: 18, color: purple),
              const SizedBox(width: 8),
              Text(
                _formatDate(expense.createdAt),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Type',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        expense.category ?? 'Uncategorized',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total Expense',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    Text(
                      '\$${expense.amount.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
