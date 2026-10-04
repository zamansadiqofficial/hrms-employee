import '../models/task_model.dart';

class TasksState {
  final bool isLoading;
  final String? errorMessage;
  final List<MyTask> tasks;

  const TasksState({this.isLoading = false, this.errorMessage, this.tasks = const []});

  /// Most recently created tasks first — what the home screen shows a
  /// short preview of.
  List<MyTask> get recent {
    final sorted = [...tasks]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  TasksState copyWith({bool? isLoading, String? errorMessage, List<MyTask>? tasks}) {
    return TasksState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      tasks: tasks ?? this.tasks,
    );
  }
}
