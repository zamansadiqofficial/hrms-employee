import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LeaveTabNotifier extends Notifier<String> {
  @override
  String build() => 'review'; // default selected tab

  void setTab(String tab) {
    state = tab.toLowerCase();
  }
}

final leaveTabProvider = NotifierProvider<LeaveTabNotifier, String>(
  LeaveTabNotifier.new,
);

class LeaveTabFilter extends StatelessWidget {
  final String selectedTab; // Accepts 'Review', 'Approved', 'Rejected'
  final ValueChanged<String> onTabChanged;

  const LeaveTabFilter({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
  });

  static const primaryColor = Color(0xFF6C5CE7);

  @override
  Widget build(BuildContext context) {
    final tabs = ['Review', 'Approved', 'Rejected'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = selectedTab.toLowerCase() == tab.toLowerCase();

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTabChanged(tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                child: Text(
                  tab,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey.shade700,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
