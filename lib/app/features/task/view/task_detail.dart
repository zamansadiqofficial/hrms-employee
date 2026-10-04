// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/task_model.dart';
import '../provider/task_provider.dart';

/// Full detail view for one task: description, status, comment history,
/// and the "report completion" flow — the employee writes what they did,
/// which is saved as a task_comment, then the task is marked done.
class TaskDetailScreen extends ConsumerStatefulWidget {
  const TaskDetailScreen({super.key, required this.task});
  final MyTask task;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  List<TaskComment>? _comments;
  bool _loadingComments = true;
  final _completionController = TextEditingController();
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    try {
      final comments = await ref.read(tasksProvider.notifier).fetchComments(widget.task.id);
      if (mounted) setState(() { _comments = comments; _loadingComments = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingComments = false);
    }
  }

  Future<void> _submitCompletion() async {
    setState(() { _submitting = true; _errorText = null; });
    final error = await ref
        .read(tasksProvider.notifier)
        .reportCompletion(widget.task.id, _completionController.text);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      setState(() => _errorText = error);
      return;
    }
    Navigator.of(context).pop(); // back to task list, now refreshed as done
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task marked complete')),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'done':
        return Colors.green;
      case 'in_progress':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isDone = task.status == 'done';

    return Scaffold(
      appBar: AppBar(title: const Text('Task details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(task.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ),
              Chip(
                label: Text(task.status.replaceAll('_', ' ')),
                backgroundColor: _statusColor(task.status).withOpacity(0.15),
                labelStyle: TextStyle(color: _statusColor(task.status)),
                side: BorderSide.none,
              ),
            ],
          ),
          if (task.dueDate != null) ...[
            const SizedBox(height: 4),
            Text('Due ${task.dueDate}', style: Theme.of(context).textTheme.bodyMedium),
          ],
          if (task.description != null) ...[
            const SizedBox(height: 16),
            Text(task.description!, style: Theme.of(context).textTheme.bodyLarge),
          ],
          const SizedBox(height: 24),
          Text('Activity', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (_loadingComments)
            const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
          else if ((_comments ?? []).isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text('No updates yet.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            )
          else
            ...(_comments!.map((c) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.employeeName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(c.comment),
                      ],
                    ),
                  ),
                ))),
          if (!isDone) ...[
            const SizedBox(height: 24),
            Text('Report completion', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _completionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'What did you do? Any notes for your manager...',
                border: OutlineInputBorder(),
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(_errorText!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submitCompletion,
                icon: _submitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.check_circle_outline),
                label: const Text('Mark as complete'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}