import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../provider/attendance_provider.dart';
import '../widgets/attendance_header.dart';
import '../widgets/attendance_history_item.dart';
import '../widgets/attendance_sheets.dart';
import '../widgets/attendance_stat_card.dart';
import 'clockIn_screen.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  Color get _purple => const Color(0xFF6C5DD3);

  Future<void> _handleClockInTap(BuildContext context, WidgetRef ref) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const ClockInAreaScreen()));
    ref.read(attendanceProvider.notifier).fetchSummary();
  }

  Future<void> _handleClockOutTap(BuildContext context, WidgetRef ref) async {
    final state = ref.read(attendanceProvider);
    final confirmed = await AttendanceSheets.showConfirmClockout(
      context: context,
      todayHours: state.todayHours,
      primaryColor: _purple,
    );

    if (confirmed != true || !context.mounted) return;

    final error = await ref.read(attendanceProvider.notifier).checkOut();
    if (!context.mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    AttendanceSheets.showClockoutSuccess(
      context: context,
      primaryColor: _purple,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(attendanceProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),

      body: RefreshIndicator(
        onRefresh: () => ref.read(attendanceProvider.notifier).fetchSummary(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ---- Purple Header & Overlapping Stat Card Section ----
            SliverToBoxAdapter(
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  const SizedBox(height: 300, width: double.infinity),
                  AttendanceHeader(),
                  Positioned(
                    bottom: -50,
                    left: 16,
                    right: 16,
                    child: AttendanceStatCard(
                      primaryColor: _purple,
                      onClockIn: () => _handleClockInTap(context, ref),
                      onTakeBreak: () =>
                          ref.read(attendanceProvider.notifier).startBreak(),
                      onBackToWork: () =>
                          ref.read(attendanceProvider.notifier).endBreak(),
                      onClockOut: () => _handleClockOutTap(context, ref),
                    ),
                  ),
                ],
              ),
            ),

            // ---- Section Header ----
            const SliverToBoxAdapter(child: SizedBox(height: 60)),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Text(
                  'Attendance Records',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E1B18),
                  ),
                ),
              ),
            ),

            // ---- History / Records List ----
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: state.history.isEmpty
                  ? const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 20),
                          child: Text(
                            "No Records Found",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = state.history[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AttendanceHistory(
                            checkIn: item.checkIn,
                            checkOut: item.checkOut,
                            hoursWorked: item.hoursWorked,
                            primaryColor: _purple,
                          ),
                        );
                      }, childCount: state.history.length),
                    ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}
