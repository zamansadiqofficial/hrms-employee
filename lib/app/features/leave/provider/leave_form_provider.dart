import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'leave_provider.dart';

class LeaveFormState {
  final LeaveType? selectedType;
  final DateTimeRange? selectedDuration;
  final String? errorMessage;

  const LeaveFormState({
    this.selectedType,
    this.selectedDuration,
    this.errorMessage,
  });

  LeaveFormState copyWith({
    LeaveType? selectedType,
    DateTimeRange? selectedDuration,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LeaveFormState(
      selectedType: selectedType ?? this.selectedType,
      selectedDuration: selectedDuration ?? this.selectedDuration,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class LeaveFormNotifier extends StateNotifier<LeaveFormState> {
  LeaveFormNotifier() : super(const LeaveFormState());

  void selectType(LeaveType? type) {
    state = state.copyWith(selectedType: type, clearError: true);
  }

  void selectDuration(DateTime start, DateTime? end) {
    state = state.copyWith(
      selectedDuration: DateTimeRange(start: start, end: end ?? start),
      clearError: true,
    );
  }

  void setError(String? error) {
    state = state.copyWith(errorMessage: error);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final leaveFormProvider =
    StateNotifierProvider.autoDispose<LeaveFormNotifier, LeaveFormState>(
      (ref) => LeaveFormNotifier(),
    );
