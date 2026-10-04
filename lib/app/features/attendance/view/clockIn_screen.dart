// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/provider/profile_provider.dart';
import '../provider/attendance_provider.dart';
import '../provider/clock_in_area_provider.dart';
import '../widgets/mapSection.dart';
import 'selfie_clockIn_screen.dart';

class ClockInAreaScreen extends ConsumerStatefulWidget {
  const ClockInAreaScreen({super.key});

  @override
  ConsumerState<ClockInAreaScreen> createState() => _ClockInAreaScreenState();
}

class _ClockInAreaScreenState extends ConsumerState<ClockInAreaScreen> {
  Color get _purple => const Color(0xFF6C5DD3);

  WorkSchedule? _schedule;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSchedule());
  }

  Future<void> _loadSchedule() async {
    final schedule = await ref.read(attendanceProvider.notifier).fetchMySchedule();
    if (mounted) setState(() => _schedule = schedule);
  }
  

  @override
  Widget build(BuildContext context) {
    final areaState = ref.watch(clockInAreaProvider);
    final profile = ref.watch(profileProvider).profile;
    final now = DateTime.now();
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
    final dateLabel = '${now.day} ${months[now.month]} ${now.year}';

    
    final isButtonDisabled =
        areaState.isLoadingLocation ||
        !areaState.isInsideGeofence ||
        areaState.locationError != null;
    
        

    return Scaffold(
      appBar: AppBar(title: const Text('Clock In Area')),
      body: ListView(
        children: [
          MapSection(
            isLoading: areaState.isLoadingLocation,
            isInsideGeofence: areaState.isInsideGeofence,
            primaryColor: _purple,
            profile: profile,
          ),
          StatusBanner(
            isInsideGeofence: areaState.isInsideGeofence,
            locationError: areaState.locationError,
            primaryColor: _purple,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MY PROFILE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundImage: profile?.avatarUrl != null
                            ? NetworkImage(profile!.avatarUrl!)
                            : null,
                        child: profile?.avatarUrl == null
                            ? const Icon(Icons.person_outline)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  profile?.fullName ?? '—',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(Icons.verified, size: 14, color: _purple),
                              ],
                            ),
                            Text(
                              dateLabel,
                              style: TextStyle(color: _purple, fontSize: 12),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 12,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  areaState.currentLat != null
                                      ? 'Lat ${areaState.currentLat!.toStringAsFixed(5)} Long ${areaState.currentLng!.toStringAsFixed(3)}'
                                      : 'Locating...',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'SCHEDULE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ScheduleBlock(label: 'CLOCK IN', time: _schedule?.clockInLabel ?? '09:00'),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ScheduleBlock(label: 'CLOCK OUT', time: '05:00'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
      bottomNavigationBar: Container(
        color: Theme.of(context).colorScheme.onPrimary,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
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
              onPressed: isButtonDisabled
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => SelfieClockInScreen(
                          lat: areaState.currentLat,
                          lng: areaState.currentLng,
                        ),
                      ),
                    ),
              child: const Text(
                'Selfie To Clock In',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
