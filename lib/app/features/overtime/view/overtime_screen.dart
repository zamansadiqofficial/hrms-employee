import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../provider/overtime_provider.dart';

final _overtimeRequestDateProvider = StateProvider.autoDispose<DateTime?>(
  (ref) => null,
);
final _overtimeRequestErrorProvider = StateProvider.autoDispose<String?>(
  (ref) => null,
);

class OvertimeScreen extends ConsumerStatefulWidget {
  const OvertimeScreen({super.key});

  @override
  ConsumerState<OvertimeScreen> createState() => _OvertimeScreenState();
}

class _OvertimeScreenState extends ConsumerState<OvertimeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(overtimeProvider.notifier).fetchRequests();
      ref
          .read(overtimeProvider.notifier)
          .fetchHoursSummary(period: ref.read(overtimeSummaryPeriodProvider));
    });
  }

  Future<void> _showRequestDialog() async {
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => const _OvertimeRequestDialog(),
    );

    if (submitted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Overtime request submitted')),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(overtimeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Overtime & Hours')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showRequestDialog,
        icon: const Icon(Icons.more_time_outlined),
        label: const Text('Request'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(overtimeProvider.notifier).fetchRequests();
          await ref
              .read(overtimeProvider.notifier)
              .fetchHoursSummary(
                period: ref.read(overtimeSummaryPeriodProvider),
              );
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---- Worked hours summary ----
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Worked hours',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final period = ref.watch(overtimeSummaryPeriodProvider);
                    return SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'weekly', label: Text('Weekly')),
                        ButtonSegment(value: 'monthly', label: Text('Monthly')),
                      ],
                      selected: {period},
                      onSelectionChanged: (selection) {
                        final selectedPeriod = selection.first;
                        ref.read(overtimeSummaryPeriodProvider.notifier).state =
                            selectedPeriod;
                        ref
                            .read(overtimeProvider.notifier)
                            .fetchHoursSummary(period: selectedPeriod);
                      },
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (state.hoursSummary.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No attendance data yet.'),
              )
            else
              Card(
                child: Column(
                  children: state.hoursSummary
                      .map(
                        (p) => ListTile(
                          dense: true,
                          title: Text(p.periodStart),
                          trailing: Text(
                            '${p.totalHours.toStringAsFixed(1)}h',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

            const SizedBox(height: 24),
            Text(
              'Overtime requests',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (state.requests.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No overtime requests yet.'),
              )
            else
              ...state.requests.map(
                (r) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _statusColor(
                        r.status,
                      ).withValues(alpha: 0.15),
                      child: Icon(
                        Icons.more_time_outlined,
                        color: _statusColor(r.status),
                        size: 20,
                      ),
                    ),
                    title: Text('${r.workDate} — ${r.hours}h'),
                    subtitle: r.status == 'approved' && r.hourlyRate != null
                        ? Text(
                            'Rate \$${r.hourlyRate!.toStringAsFixed(2)}/h · Est. pay \$${r.estimatedPay.toStringAsFixed(2)}',
                          )
                        : (r.reason != null ? Text(r.reason!) : null),
                    trailing: Chip(label: Text(r.status)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OvertimeRequestDialog extends ConsumerStatefulWidget {
  const _OvertimeRequestDialog();

  @override
  ConsumerState<_OvertimeRequestDialog> createState() =>
      _OvertimeRequestDialogState();
}

class _OvertimeRequestDialogState
    extends ConsumerState<_OvertimeRequestDialog> {
  final _hoursController = TextEditingController();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _hoursController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final workDate = ref.read(_overtimeRequestDateProvider);
    final hours = double.tryParse(_hoursController.text.trim());
    if (workDate == null || hours == null || hours <= 0) {
      ref.read(_overtimeRequestErrorProvider.notifier).state =
          'Enter a valid date and hours';
      return;
    }

    final error = await ref
        .read(overtimeProvider.notifier)
        .submitRequest(
          workDate: workDate,
          hours: hours,
          reason: _reasonController.text.trim(),
        );
    if (!mounted) return;
    if (error != null) {
      ref.read(_overtimeRequestErrorProvider.notifier).state = error;
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final workDate = ref.watch(_overtimeRequestDateProvider);
    final errorText = ref.watch(_overtimeRequestErrorProvider);

    return AlertDialog(
      title: const Text('Request overtime'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                workDate == null
                    ? 'Date worked'
                    : workDate.toString().substring(0, 10),
              ),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now().subtract(const Duration(days: 60)),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  ref.read(_overtimeRequestDateProvider.notifier).state =
                      picked;
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hoursController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Hours'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _reasonController,
              decoration: const InputDecoration(labelText: 'Reason (optional)'),
              maxLines: 2,
            ),
            if (errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                errorText,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Submit')),
      ],
    );
  }
}
