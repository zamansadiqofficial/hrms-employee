// ignore_for_file: deprecated_member_use, file_names

import 'package:flutter/material.dart';
import '../../profile/models/profile_model.dart';
import 'map_grid_painter.dart';

class MapSection extends StatelessWidget {
  final bool isLoading;
  final bool isInsideGeofence;
  final Color primaryColor;
  final MyProfile? profile;

  const MapSection({
    super.key,
    required this.isLoading,
    required this.isInsideGeofence,
    required this.primaryColor,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = isInsideGeofence ? primaryColor : Colors.red;

    return Container(
      height: 340,
      color: const Color(0xFFEDEDF5),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const CustomPaint(
            size: Size.fromHeight(340),
            painter: MapGridPainter(),
          ),
          if (isLoading)
            const CircularProgressIndicator()
          else ...[
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: themeColor.withOpacity(0.08),
                border: Border.all(
                  color: themeColor.withOpacity(0.4),
                  width: 1.5,
                ),
              ),
            ),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: themeColor, width: 2),
                image: profile?.avatarUrl != null
                    ? DecorationImage(
                        image: NetworkImage(profile!.avatarUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: profile?.avatarUrl == null
                  ? Icon(Icons.person, color: themeColor)
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

class StatusBanner extends StatelessWidget {
  final bool isInsideGeofence;
  final String? locationError;
  final Color primaryColor;

  const StatusBanner({
    super.key,
    required this.isInsideGeofence,
    required this.locationError,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isInsideGeofence ? primaryColor : Colors.red.shade600,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    locationError ??
                        (isInsideGeofence
                            ? 'You are in the clock-in area!'
                            : "You're outside the clock-in area"),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    locationError != null
                        ? 'Enable location to continue'
                        : (isInsideGeofence
                            ? 'Now you can press clock in in this area'
                            : 'Move closer to the office to clock in'),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.watch_later_outlined,
              color: Colors.white.withOpacity(0.85),
              size: 32,
            ),
          ],
        ),
      ),
    );
  }
}

class ScheduleBlock extends StatelessWidget {
  final String label;
  final String time;

  const ScheduleBlock({
    super.key,
    required this.label,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(letterSpacing: 0.5),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
        ],
      ),
    );
  }
}