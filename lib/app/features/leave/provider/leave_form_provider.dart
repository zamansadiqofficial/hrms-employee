import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

// Replace dynamic with your actual LeaveType model
class LeaveFormState {
  final dynamic selectedType;
  final DateTimeRange? selectedDuration;
  final String? errorMessage;

  const LeaveFormState({
    this.selectedType,
    this.selectedDuration,
    this.errorMessage,
  });

  LeaveFormState copyWith({
    dynamic selectedType,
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

  void selectType(dynamic type) {
    state = state.copyWith(selectedType: type, clearError: true);
  }

  void selectDuration(DateTime start, DateTime? end) {
    state = state.copyWith(
      selectedDuration: DateTimeRange(
        start: start,
        end: end ?? start,
      ),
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