import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/remote_work_provider.dart';

class RemoteWorkScreen extends ConsumerStatefulWidget {
  const RemoteWorkScreen({super.key});

  @override
  ConsumerState<RemoteWorkScreen> createState() => _RemoteWorkScreenState();
}

class _RemoteWorkScreenState extends ConsumerState<RemoteWorkScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(remoteWorkProvider.notifier).fetchRequests();
    });
  }

  Future<void> _showRequestDialog() async {
    final requestForm = ValueNotifier(const _RemoteWorkRequestForm());
    final reasonController = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => ValueListenableBuilder<_RemoteWorkRequestForm>(
        valueListenable: requestForm,
        builder: (context, form, _) => AlertDialog(
          title: const Text('Request remote work'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    form.start == null
                        ? 'Start date'
                        : form.start.toString().substring(0, 10),
                  ),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      requestForm.value = form.copyWith(start: picked);
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    form.end == null
                        ? 'End date'
                        : form.end.toString().substring(0, 10),
                  ),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: form.start ?? DateTime.now(),
                      firstDate: form.start ?? DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      requestForm.value = form.copyWith(end: picked);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonController,
                  decoration: const InputDecoration(
                    labelText: 'Reason (optional)',
                  ),
                  maxLines: 2,
                ),
                if (form.errorText != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    form.errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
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
            FilledButton(
              onPressed: () async {
                if (form.start == null || form.end == null) {
                  requestForm.value = form.copyWith(
                    errorText: 'Select both dates',
                  );
                  return;
                }
                final error = await ref
                    .read(remoteWorkProvider.notifier)
                    .submitRequest(
                      startDate: form.start!,
                      endDate: form.end!,
                      reason: reasonController.text.trim(),
                    );
                if (error != null) {
                  requestForm.value = form.copyWith(errorText: error);
                  return;
                }
                if (context.mounted) Navigator.of(context).pop(true);
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
    requestForm.dispose();
    reasonController.dispose();

    if (submitted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Remote work request submitted')),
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
    final state = ref.watch(remoteWorkProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Remote Work')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showRequestDialog,
        icon: const Icon(Icons.home_work_outlined),
        label: const Text('Request'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(remoteWorkProvider.notifier).fetchRequests(),
        child: state.requests.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('No remote work requests yet.')),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.requests.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final r = state.requests[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _statusColor(
                        r.status,
                      ).withValues(alpha: 0.15),
                      child: Icon(
                        Icons.home_work_outlined,
                        color: _statusColor(r.status),
                        size: 20,
                      ),
                    ),
                    title: Text('${r.startDate} → ${r.endDate}'),
                    subtitle: r.reason != null ? Text(r.reason!) : null,
                    trailing: Chip(label: Text(r.status)),
                  );
                },
              ),
      ),
    );
  }
}

class _RemoteWorkRequestForm {
  const _RemoteWorkRequestForm({this.start, this.end, this.errorText});

  final DateTime? start;
  final DateTime? end;
  final String? errorText;

  _RemoteWorkRequestForm copyWith({
    DateTime? start,
    DateTime? end,
    String? errorText,
  }) {
    return _RemoteWorkRequestForm(
      start: start ?? this.start,
      end: end ?? this.end,
      errorText: errorText,
    );
  }
}
