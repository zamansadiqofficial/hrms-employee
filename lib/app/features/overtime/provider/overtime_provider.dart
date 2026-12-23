import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';

class OvertimeRequest {
  final String id;
  final String workDate;
  final double hours;
  final double? hourlyRate;
  final double estimatedPay;
  final String? reason;
  final String status;

  OvertimeRequest({
    required this.id,
    required this.workDate,
    required this.hours,
    this.hourlyRate,
    required this.estimatedPay,
    this.reason,
    required this.status,
  });

  factory OvertimeRequest.fromJson(Map<String, dynamic> json) =>
      OvertimeRequest(
        id: json['id'] as String,
        workDate: json['work_date'] as String,
        hours: (json['hours'] as num).toDouble(),
        hourlyRate: (json['hourly_rate'] as num?)?.toDouble(),
        estimatedPay: (json['estimated_pay'] as num?)?.toDouble() ?? 0,
        reason: json['reason'] as String?,
        status: json['status'] as String,
      );
}

class HoursSummaryPoint {
  final String periodStart;
  final double totalHours;
  HoursSummaryPoint({required this.periodStart, required this.totalHours});
  factory HoursSummaryPoint.fromJson(Map<String, dynamic> json) =>
      HoursSummaryPoint(
        periodStart: json['period_start'] as String,
        totalHours: (json['total_hours'] as num?)?.toDouble() ?? 0,
      );
}

class OvertimeState {
  final bool isLoading;
  final String? errorMessage;
  final List<OvertimeRequest> requests;
  final List<HoursSummaryPoint> hoursSummary;

  const OvertimeState({
    this.isLoading = false,
    this.errorMessage,
    this.requests = const [],
    this.hoursSummary = const [],
  });

  OvertimeState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<OvertimeRequest>? requests,
    List<HoursSummaryPoint>? hoursSummary,
  }) {
    return OvertimeState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      requests: requests ?? this.requests,
      hoursSummary: hoursSummary ?? this.hoursSummary,
    );
  }
}

class OvertimeNotifier extends StateNotifier<OvertimeState> {
  OvertimeNotifier(this._ref) : super(const OvertimeState());
  final Ref _ref;

  Future<void> fetchRequests() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/overtime');
      final list = (response.data['requests'] as List)
          .map((j) => OvertimeRequest.fromJson(j as Map<String, dynamic>))
          .toList();
      state = state.copyWith(isLoading: false, requests: list);
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null
          ? e.response!.data['error'] as String
          : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  Future<void> fetchHoursSummary({String period = 'monthly'}) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get(
        '/overtime/hours-summary',
        queryParameters: {'period': period},
      );
      final list = (response.data['summary'] as List)
          .map((j) => HoursSummaryPoint.fromJson(j as Map<String, dynamic>))
          .toList();
      state = state.copyWith(hoursSummary: list);
    } on DioException catch (_) {}
  }

  Future<String?> submitRequest({
    required DateTime workDate,
    required double hours,
    String? reason,
  }) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post(
        '/overtime',
        data: {
          'workDate': workDate.toIso8601String().substring(0, 10),
          'hours': hours,
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
      );
      await fetchRequests();
      return null;
    } on DioException catch (e) {
      return e.response?.data is Map && e.response?.data['error'] != null
          ? e.response!.data['error'] as String
          : 'Could not reach the server';
    }
  }
}

final overtimeProvider = StateNotifierProvider<OvertimeNotifier, OvertimeState>(
  (ref) {
    return OvertimeNotifier(ref);
  },
);

final overtimeSummaryPeriodProvider = StateProvider<String>((ref) => 'monthly');
