import '../models/attendance_model.dart';
import 'attendance_provider.dart';

class AttendanceState {
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final AttendanceStatus status;
  final double todayHours;
  final double thisPayPeriodHours;
  final List<AttendanceHistoryItem> history;

  const AttendanceState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.status = AttendanceStatus.notClockedIn,
    this.todayHours = 0,
    this.thisPayPeriodHours = 0,
    this.history = const [],
  });

  AttendanceState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    AttendanceStatus? status,
    double? todayHours,
    double? thisPayPeriodHours,
    List<AttendanceHistoryItem>? history,
  }) {
    return AttendanceState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
      status: status ?? this.status,
      todayHours: todayHours ?? this.todayHours,
      thisPayPeriodHours: thisPayPeriodHours ?? this.thisPayPeriodHours,
      history: history ?? this.history,
    );
  }
}