// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../provider/leave_provider.dart';
import '../widgets/leave_filter_tab.dart';
import '../widgets/leave_header_banner.dart';
import '../widgets/leave_item_card.dart';
import 'leave_request.dart';
import '../widgets/leave_summary_card.dart';

enum LeaveTab { all, pending, approved, rejected }

final leaveTabFilterProvider = StateProvider<LeaveTab>((ref) {
  return LeaveTab.all; // Default selected tab
});

class LeaveScreen extends ConsumerStatefulWidget {
  const LeaveScreen({super.key});

  @override
  ConsumerState<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends ConsumerState<LeaveScreen> {
  //String _selectedTab = 'approved';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(leaveProvider.notifier).fetchAll();
    });
  }

  Future<void> _showRequestDialog() async {
    final submitted = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const SubmitLeaveScreen()));

    if (submitted == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Leave request submitted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(leaveProvider);
final selectedTab = ref.watch(leaveTabFilterProvider);

// Map LeaveTab enum to the string name expected by LeaveTabFilter
final String activeTabName = switch (selectedTab) {
  LeaveTab.pending => 'Review',
  LeaveTab.approved => 'Approved',
  LeaveTab.rejected => 'Rejected',
  _ => 'Review',
};

final filteredRequests = state.requests.where((r) {
  final status = (r.status as String? ?? '').toLowerCase();
  
  if (selectedTab == LeaveTab.pending) {
    return status == 'pending' || status == 'review';
  }
  if (selectedTab == LeaveTab.all) {
    return true;
  }
  
  return status == selectedTab.name.toLowerCase();
}).toList();

    

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(leaveProvider.notifier).fetchAll(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // Header & Summary Stack
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const LeaveHeaderBanner(),
                        Positioned(
                          top: 140,
                          left: 16,
                          right: 16,
                          child: LeaveSummaryCard(
                            available: state.availableCount,
                            used: state.usedCount,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 150), // Spacing for floating card

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          // Tab Bar (Review | Approved | Rejected)
                          LeaveTabFilter(
  selectedTab: activeTabName,
  onTabChanged: (tab) {
    final lower = tab.toLowerCase();
    ref.read(leaveTabFilterProvider.notifier).state = switch (lower) {
      'review' => LeaveTab.pending,
      'approved' => LeaveTab.approved,
      'rejected' => LeaveTab.rejected,
      _ => LeaveTab.all,
    };
  },
),
                          const SizedBox(height: 16),

                          // List of Leave Cards
                          if (filteredRequests.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 32),
                              child: Text(
                                'No requests found.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          else
                            ...filteredRequests.map(
                              (r) => LeaveItemCard(request: r),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Floating Submit Button
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _showRequestDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C5CE7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Submit Leave',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
