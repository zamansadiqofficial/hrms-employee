// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/task_model.dart';
import '../provider/task_provider.dart';

class CompletionSubmissionState {
  const CompletionSubmissionState({this.isSubmitting = false, this.errorText});

  final bool isSubmitting;
  final String? errorText;
}

final _completionSubmissionProvider = StateProvider.autoDispose
    .family<CompletionSubmissionState, String>(
      (ref, taskId) => const CompletionSubmissionState(),
    );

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
  final _completionController = TextEditingController();

  Future<void> _submitCompletion() async {
    final submissionProvider = _completionSubmissionProvider(widget.task.id);
    ref.read(submissionProvider.notifier).state =
        const CompletionSubmissionState(isSubmitting: true);
    final error = await ref
        .read(tasksProvider.notifier)
        .reportCompletion(widget.task.id, _completionController.text);
    if (!mounted) return;
    ref.read(submissionProvider.notifier).state = CompletionSubmissionState(
      errorText: error,
    );
    if (error != null) {
      return;
    }
    Navigator.of(context).pop(); // back to task list, now refreshed as done
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Task marked complete')));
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
    final comments = ref.watch(taskCommentsProvider(task.id));
    final submission = ref.watch(_completionSubmissionProvider(task.id));

    return Scaffold(
      appBar: AppBar(title: const Text('Task details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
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
            Text(
              'Due ${task.dueDate}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (task.description != null) ...[
            const SizedBox(height: 16),
            Text(
              task.description!,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'Activity',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ...comments.when(
            loading: () => [
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              ),
            ],
            error: (error, stackTrace) => [
              Text(
                'Could not load task updates: $error',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              TextButton(
                onPressed: () => ref.invalidate(taskCommentsProvider(task.id)),
                child: const Text('Retry'),
              ),
            ],
            data: (items) => items.isEmpty
                ? [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No updates yet.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ]
                : items
                      .map(
                        (comment) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  comment.employeeName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(comment.comment),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
          ),
          if (!isDone) ...[
            const SizedBox(height: 24),
            Text(
              'Report completion',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _completionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'What did you do? Any notes for your manager...',
                border: OutlineInputBorder(),
              ),
            ),
            if (submission.errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                submission.errorText!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: submission.isSubmitting ? null : _submitCompletion,
                icon: submission.isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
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
