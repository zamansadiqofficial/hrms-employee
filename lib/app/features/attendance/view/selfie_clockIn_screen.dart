// ignore_for_file: deprecated_member_use, file_names

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../provider/attendance_provider.dart';
import '../provider/selfie_clock_in_provider.dart';

class SelfieClockInScreen extends ConsumerStatefulWidget {
  const SelfieClockInScreen({super.key, required this.lat, required this.lng});
  final double? lat;
  final double? lng;

  @override
  ConsumerState<SelfieClockInScreen> createState() =>
      _SelfieClockInScreenState();
}

class _SelfieClockInScreenState extends ConsumerState<SelfieClockInScreen> {
  final _notesController = TextEditingController();
  Color get _purple => const Color(0xFF6C5DD3);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selfieClockInProvider.notifier).takePhoto();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _timestampLabel() {
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final offset = now.timeZoneOffset;
    final offsetHours = offset.inHours;
    return '${now.month}/${now.day}/${now.year % 100} $hour:$minute$period GMT ${offsetHours >= 0 ? '+' : ''}$offsetHours:00';
  }

  Future<void> _handleClockIn() async {
    final photo = ref.read(selfieClockInProvider).photo;
    if (photo == null) return;

    final bytes = await photo.readAsBytes();
    final ext = photo.path.split('.').last.toLowerCase();

    final error = await ref
        .read(attendanceProvider.notifier)
        .checkIn(
          lat: widget.lat,
          lng: widget.lng,
          notes: _notesController.text.trim(),
          selfieBytes: bytes,
          selfieExt: ext,
        );

    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    await _showSuccessSheet();
  }

  Future<void> _showSuccessSheet() {
    return showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _purple,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 20),
            Text(
              'Clock-In Successful!',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              "You're all set! Your clock-in was successful. Head over to your dashboard to see your assigned tasks.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _purple),
                onPressed: () {
                  Navigator.of(context).pop(); // close sheet
                  Navigator.of(context).pop(); // back to Clock In Area
                  Navigator.of(context).pop(); // back to main Attendance screen
                },
                child: const Text('Go To Clock In Page'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(attendanceProvider);
    final selfieState = ref.watch(selfieClockInProvider);
    final photo = selfieState.photo;

    return Scaffold(
      appBar: AppBar(title: const Text('Selfie To Clock In')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  photo == null
                      ? Container(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : Image.file(File(photo.path), fit: BoxFit.cover),
                  if (photo != null)
                    Positioned(
                      left: 16,
                      bottom: 70,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.lat != null)
                            Text(
                              'Lat : ${widget.lat!.toStringAsFixed(5)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                shadows: [Shadow(blurRadius: 4)],
                              ),
                            ),
                          if (widget.lng != null)
                            Text(
                              'Long : ${widget.lng!.toStringAsFixed(3)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                shadows: [Shadow(blurRadius: 4)],
                              ),
                            ),
                          Text(
                            _timestampLabel(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              shadows: [Shadow(blurRadius: 4)],
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (photo != null)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: SizedBox(
                        height: 44,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: _purple.withOpacity(0.9),
                          ),
                          onPressed: () => ref
                              .read(selfieClockInProvider.notifier)
                              .takePhoto(),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Retake Photo'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Clock In Notes (Optional)',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Clock-in Notes'),
          ),
          if (state.errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              state.errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 90),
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
              onPressed: (photo == null || state.isSubmitting)
                  ? null
                  : _handleClockIn,
              child: state.isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Clock In',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ),
   
    );
  }
}
