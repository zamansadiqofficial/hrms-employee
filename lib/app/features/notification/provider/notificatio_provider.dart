import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

class NotificationItem {
  final String id;
  final String title;
  final String? body;
  final bool isRead;
  final String createdAt;

  NotificationItem({
    required this.id,
    required this.title,
    this.body,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String?,
        isRead: json['is_read'] as bool? ?? false,
        createdAt: json['created_at'] as String,
      );
}

class NotificationsState {
  final bool isLoading;
  final String? errorMessage;
  final List<NotificationItem> notifications;

  const NotificationsState({this.isLoading = false, this.errorMessage, this.notifications = const []});

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  NotificationsState copyWith({bool? isLoading, String? errorMessage, List<NotificationItem>? notifications}) {
    return NotificationsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      notifications: notifications ?? this.notifications,
    );
  }
}

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  NotificationsNotifier(this._ref) : super(const NotificationsState());
  final Ref _ref;

  Future<void> fetchNotifications() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/notifications');
      final list = (response.data['notifications'] as List)
          .map((j) => NotificationItem.fromJson(j as Map<String, dynamic>))
          .toList();
      state = state.copyWith(isLoading: false, notifications: list);
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null
          ? e.response!.data['error'] as String
          : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.patch('/notifications/$id/read');
      await fetchNotifications();
    } on DioException catch (_) {
      // Silent — not critical enough to surface an error for a read-state toggle.
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.patch('/notifications/read-all');
      await fetchNotifications();
    } on DioException catch (_) {}
  }
}

final notificationsProvider = StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  return NotificationsNotifier(ref);
});