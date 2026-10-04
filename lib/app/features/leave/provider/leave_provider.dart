import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

// ==========================================
// MODELS
// ==========================================

class LeaveType {
  final String id;
  final String name;

  LeaveType({required this.id, required this.name});

  factory LeaveType.fromJson(Map<String, dynamic> json) =>
      LeaveType(id: json['id'] as String, name: json['name'] as String);
}

class LeaveRequestItem {
  final String id;
  final String leaveType;
  final String startDate;
  final String endDate;
  final String status;
  final String? reason;
  final String? approverName;

  LeaveRequestItem({
    required this.id,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.reason,
    this.approverName,
  });

  factory LeaveRequestItem.fromJson(Map<String, dynamic> json) {
    String typeName = 'General';
    if (json['leave_type'] is String) {
      typeName = json['leave_type'];
    } else if (json['leave_type'] is Map &&
        json['leave_type']['name'] != null) {
      typeName = json['leave_type']['name'];
    } else if (json['leaveType'] != null) {
      typeName = json['leaveType'].toString();
    }

    return LeaveRequestItem(
      id: json['id'] as String,
      leaveType: typeName,
      startDate:
          json['start_date'] as String? ?? json['startDate'] as String? ?? '',
      endDate: json['end_date'] as String? ?? json['endDate'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      reason: json['reason'] as String?,
      approverName:
          json['approver_name'] as String? ??
          json['approverName'] as String? ??
          (json['approvedBy'] is Map ? json['approvedBy']['name'] : null),
    );
  }

  /// Calculates total leave duration in days dynamically
  int get daysCount {
    try {
      final start = DateTime.parse(startDate);
      final end = DateTime.parse(endDate);
      final diff = end.difference(start).inDays + 1;
      return diff > 0 ? diff : 1;
    } catch (_) {
      return 1;
    }
  }
}

// ==========================================
// MAIN LEAVE STATE & NOTIFIER
// ==========================================

class LeaveState {
  final bool isLoading;
  final String? errorMessage;
  final List<LeaveType> leaveTypes;
  final List<LeaveRequestItem> requests;
  final int availableCount;
  final int usedCount;

  const LeaveState({
    this.isLoading = false,
    this.errorMessage,
    this.leaveTypes = const [],
    this.requests = const [],
    this.availableCount = 20,
    this.usedCount = 0,
  });

  LeaveState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<LeaveType>? leaveTypes,
    List<LeaveRequestItem>? requests,
    int? availableCount,
    int? usedCount,
  }) {
    return LeaveState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      leaveTypes: leaveTypes ?? this.leaveTypes,
      requests: requests ?? this.requests,
      availableCount: availableCount ?? this.availableCount,
      usedCount: usedCount ?? this.usedCount,
    );
  }
}

class LeaveNotifier extends Notifier<LeaveState> {
  @override
  LeaveState build() {
    return const LeaveState();
  }

  Future<void> fetchAll() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = ref.read(apiClientProvider).dio;
      final typesResponse = await dio.get('/leave/types');
      final requestsResponse = await dio.get('/leave');

      final typesData = typesResponse.data['leaveTypes'] as List? ?? [];
      final requestsData =
          requestsResponse.data['leaveRequests'] as List? ?? [];

      final leaveTypes = typesData
          .map((j) => LeaveType.fromJson(j as Map<String, dynamic>))
          .toList();

      final requests = requestsData
          .map((j) => LeaveRequestItem.fromJson(j as Map<String, dynamic>))
          .toList();

      final available = requestsResponse.data['availableCount'] as int? ?? 20;
      final used =
          requestsResponse.data['usedCount'] as int? ??
          requests
              .where((r) => r.status.toLowerCase() == 'approved')
              .fold<int>(0, (sum, r) => sum + r.daysCount);

      state = state.copyWith(
        isLoading: false,
        leaveTypes: leaveTypes,
        requests: requests,
        availableCount: available,
        usedCount: used,
      );
    } on DioException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractError(e));
    }
  }

  Future<String?> submitRequest({
    required String leaveTypeId,
    required DateTime startDate,
    required DateTime endDate,
    String? reason,
  }) async {
    try {
      final dio = ref.read(apiClientProvider).dio;
      await dio.post(
        '/leave',
        data: {
          'leaveTypeId': leaveTypeId,
          'startDate': startDate.toIso8601String().substring(0, 10),
          'endDate': endDate.toIso8601String().substring(0, 10),
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
      );
      await fetchAll();
      return null;
    } on DioException catch (e) {
      return _extractError(e);
    }
  }

  String _extractError(DioException e) {
    if (e.response?.data is Map && e.response!.data['error'] != null) {
      return e.response!.data['error'] as String;
    }
    return 'Could not reach the server';
  }
}

final leaveProvider = NotifierProvider<LeaveNotifier, LeaveState>(() {
  return LeaveNotifier();
});

// ==========================================
// REQUEST DIALOG FORM STATE & PROVIDER
// ==========================================

class LeaveFormState {
  final String? selectedTypeId;
  final DateTime? start;
  final DateTime? end;
  final String? errorText;

  LeaveFormState({this.selectedTypeId, this.start, this.end, this.errorText});

  LeaveFormState copyWith({
    String? selectedTypeId,
    DateTime? start,
    DateTime? end,
    String? errorText,
  }) {
    return LeaveFormState(
      selectedTypeId: selectedTypeId ?? this.selectedTypeId,
      start: start ?? this.start,
      end: end ?? this.end,
      errorText: errorText,
    );
  }
}

class LeaveFormNotifier extends StateNotifier<LeaveFormState> {
  LeaveFormNotifier(String? initialTypeId)
    : super(LeaveFormState(selectedTypeId: initialTypeId));

  void setSelectedType(String? typeId) {
    state = state.copyWith(selectedTypeId: typeId);
  }

  void setStartDate(DateTime date) {
    state = state.copyWith(start: date);
  }

  void setEndDate(DateTime date) {
    state = state.copyWith(end: date);
  }

  void setError(String? error) {
    state = state.copyWith(errorText: error);
  }
}

final leaveFormNotifierProvider = StateNotifierProvider.autoDispose
    .family<LeaveFormNotifier, LeaveFormState, String?>(
      (ref, initialTypeId) => LeaveFormNotifier(initialTypeId),
    );
