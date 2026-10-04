// ignore_for_file: use_null_aware_elements

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';
import '../models/attendance_model.dart';
import 'attendance_state.dart';

enum AttendanceStatus { notClockedIn, clockedIn, onBreak, clockedOut }

AttendanceStatus _statusFromString(String s) {
  switch (s) {
    case 'clocked_in':
      return AttendanceStatus.clockedIn;
    case 'on_break':
      return AttendanceStatus.onBreak;
    case 'clocked_out':
      return AttendanceStatus.clockedOut;
    default:
      return AttendanceStatus.notClockedIn;
  }
}

class OfficeLocation {
  final double? lat;
  final double? lng;
  final int radiusMeters;
  OfficeLocation({this.lat, this.lng, required this.radiusMeters});

  factory OfficeLocation.fromJson(Map<String, dynamic> json) => OfficeLocation(
        lat: (json['lat'] as num?)?.toDouble(),
        lng: (json['lng'] as num?)?.toDouble(),
        radiusMeters: json['radiusMeters'] as int? ?? 200,
      );
}



class AttendanceNotifier extends StateNotifier<AttendanceState> {
  AttendanceNotifier(this._ref) : super(const AttendanceState());
  final Ref _ref;

  Future<void> fetchSummary() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/attendance/summary');
      state = state.copyWith(
        isLoading: false,
        status: _statusFromString(response.data['status'] as String),
        todayHours: (response.data['todayHours'] as num?)?.toDouble() ?? 0,
        thisPayPeriodHours: (response.data['thisPayPeriodHours'] as num?)?.toDouble() ?? 0,
        history: (response.data['history'] as List)
            .map((j) => AttendanceHistoryItem.fromJson(j as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractError(e));
    }
  }

  Future<OfficeLocation?> fetchOfficeLocation() async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/attendance/office-location');
      return OfficeLocation.fromJson(response.data as Map<String, dynamic>);
    } on DioException {
      return null;
    }
  }

  Future<String?> checkIn({
    required double? lat,
    required double? lng,
    String? notes,
    List<int>? selfieBytes,
    String? selfieExt,
  }) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post('/attendance/check-in', data: {
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
        if (selfieBytes != null) 'selfieBase64': base64Encode(selfieBytes),
        if (selfieExt != null) 'selfieExt': selfieExt,
      });
      await fetchSummary();
      state = state.copyWith(isSubmitting: false);
      return null;
    } on DioException catch (e) {
      final msg = _extractError(e);
      state = state.copyWith(isSubmitting: false, errorMessage: msg);
      return msg;
    }
  }

  Future<void> startBreak() async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post('/attendance/break/start');
      await fetchSummary();
    } on DioException catch (e) {
      state = state.copyWith(errorMessage: _extractError(e));
    }
  }

  Future<void> endBreak() async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post('/attendance/break/end');
      await fetchSummary();
    } on DioException catch (e) {
      state = state.copyWith(errorMessage: _extractError(e));
    }
  }

  Future<String?> checkOut() async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post('/attendance/check-out');
      await fetchSummary();
      state = state.copyWith(isSubmitting: false);
      return null;
    } on DioException catch (e) {
      final msg = _extractError(e);
      state = state.copyWith(isSubmitting: false, errorMessage: msg);
      return msg;
    }
  }

  Future<WorkSchedule?> fetchMySchedule() async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/attendance/schedule');
      return WorkSchedule.fromJson(response.data as Map<String, dynamic>);
    } on DioException {
      return null;
    }
  }

  String _extractError(DioException e) {
    if (e.response?.data is Map && e.response?.data['error'] != null) {
      return e.response!.data['error'] as String;
    }
    return 'Could not reach the server';
  }
}

final attendanceProvider = StateNotifierProvider<AttendanceNotifier, AttendanceState>((ref) {
  return AttendanceNotifier(ref);
});


class WorkSchedule {
  final String? clockIn;  // 'HH:MM:SS' from Postgres time type
  final String? clockOut;
  WorkSchedule({this.clockIn, this.clockOut});

  factory WorkSchedule.fromJson(Map<String, dynamic> json) => WorkSchedule(
        clockIn: json['clock_in'] as String?,
        clockOut: json['clock_out'] as String?,
      );

  String get clockInLabel => clockIn != null ? clockIn!.substring(0, 5) : '—';
  String get clockOutLabel => clockOut != null ? clockOut!.substring(0, 5) : '—';
}
