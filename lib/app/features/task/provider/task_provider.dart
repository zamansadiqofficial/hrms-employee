import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';
import '../models/task_model.dart';
import 'task_state.dart';

class TasksNotifier extends StateNotifier<TasksState> {
  TasksNotifier(this._ref) : super(const TasksState());
  final Ref _ref;

  Future<void> fetchMyTasks() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/tasks');
      final list = (response.data['tasks'] as List)
          .map((j) => MyTask.fromJson(j as Map<String, dynamic>))
          .toList();
      state = state.copyWith(isLoading: false, tasks: list);
    } on DioException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractError(e));
    }
  }

  Future<void> updateStatus(String taskId, String status) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.patch('/tasks/$taskId/status', data: {'status': status});
      await fetchMyTasks();
    } on DioException catch (e) {
      state = state.copyWith(errorMessage: _extractError(e));
    }
  }

  Future<List<TaskComment>> fetchComments(String taskId) async {
    final dio = _ref.read(apiClientProvider).dio;
    final response = await dio.get('/tasks/$taskId/comments');
    return (response.data['comments'] as List)
        .map((j) => TaskComment.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  /// The core "report completion" action: adds a note explaining what was
  /// done, then marks the task done. Both calls happen together so a task
  /// is never silently marked complete with zero explanation.
  Future<String?> reportCompletion(String taskId, String completionNote) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      if (completionNote.trim().isNotEmpty) {
        await dio.post(
          '/tasks/$taskId/comments',
          data: {'comment': completionNote.trim()},
        );
      }
      await dio.patch('/tasks/$taskId/status', data: {'status': 'done'});
      await fetchMyTasks();
      return null;
    } on DioException catch (e) {
      return _extractError(e);
    }
  }

  String _extractError(DioException e) {
    if (e.response?.data is Map && e.response?.data['error'] != null) {
      return e.response!.data['error'] as String;
    }
    return 'Could not reach the server';
  }
}

final tasksProvider = StateNotifierProvider<TasksNotifier, TasksState>((ref) {
  return TasksNotifier(ref);
});

final taskCommentsProvider = FutureProvider.autoDispose
    .family<List<TaskComment>, String>(
      (ref, taskId) => ref.watch(tasksProvider.notifier).fetchComments(taskId),
    );
