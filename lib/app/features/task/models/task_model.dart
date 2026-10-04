class MyTask {
  final String id;
  final String title;
  final String? description;
  final String status;
  final String? dueDate;
  final String createdAt;

  MyTask({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    this.dueDate,
    required this.createdAt,
  });

  factory MyTask.fromJson(Map<String, dynamic> json) => MyTask(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        status: json['status'] as String? ?? 'todo',
        dueDate: json['due_date'] as String?,
        createdAt: json['created_at'] as String? ?? '',
      );
}

class TaskComment {
  final String id;
  final String employeeName;
  final String comment;
  final String createdAt;

  TaskComment({required this.id, required this.employeeName, required this.comment, required this.createdAt});

  factory TaskComment.fromJson(Map<String, dynamic> json) => TaskComment(
        id: json['id'] as String,
        employeeName: json['employee_name'] as String? ?? '—',
        comment: json['comment'] as String,
        createdAt: json['created_at'] as String,
      );
}