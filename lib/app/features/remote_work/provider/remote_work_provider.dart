import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../auth/provider/auth_provider.dart';

class RemoteWorkRequest {
  final String id;
  final String startDate;
  final String endDate;
  final String? reason;
  final String status;

  RemoteWorkRequest({required this.id, required this.startDate, required this.endDate, this.reason, required this.status});

  factory RemoteWorkRequest.fromJson(Map<String, dynamic> json) => RemoteWorkRequest(
        id: json['id'] as String,
        startDate: json['start_date'] as String,
        endDate: json['end_date'] as String,
        reason: json['reason'] as String?,
        status: json['status'] as String,
      );
}

class RemoteWorkState {
  final bool isLoading;
  final String? errorMessage;
  final List<RemoteWorkRequest> requests;

  const RemoteWorkState({this.isLoading = false, this.errorMessage, this.requests = const []});

  RemoteWorkState copyWith({bool? isLoading, String? errorMessage, List<RemoteWorkRequest>? requests}) {
    return RemoteWorkState(isLoading: isLoading ?? this.isLoading, errorMessage: errorMessage, requests: requests ?? this.requests);
  }
}

class RemoteWorkNotifier extends StateNotifier<RemoteWorkState> {
  RemoteWorkNotifier(this._ref) : super(const RemoteWorkState());
  final Ref _ref;

  Future<void> fetchRequests() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/remote-work');
      final list = (response.data['requests'] as List).map((j) => RemoteWorkRequest.fromJson(j as Map<String, dynamic>)).toList();
      state = state.copyWith(isLoading: false, requests: list);
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null ? e.response!.data['error'] as String : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  Future<String?> submitRequest({required DateTime startDate, required DateTime endDate, String? reason}) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post('/remote-work', data: {
        'startDate': startDate.toIso8601String().substring(0, 10),
        'endDate': endDate.toIso8601String().substring(0, 10),
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      });
      await fetchRequests();
      return null;
    } on DioException catch (e) {
      return e.response?.data is Map && e.response?.data['error'] != null ? e.response!.data['error'] as String : 'Could not reach the server';
    }
  }
}

final remoteWorkProvider = StateNotifierProvider<RemoteWorkNotifier, RemoteWorkState>((ref) {
  return RemoteWorkNotifier(ref);
});