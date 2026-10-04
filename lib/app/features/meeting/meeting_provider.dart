import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../auth/provider/auth_provider.dart';

class MeetingItem {
  final String id;
  final String title;
  final String googleMeetLink;
  final DateTime scheduledAt;
  final int durationMinutes;

  MeetingItem({
    required this.id,
    required this.title,
    required this.googleMeetLink,
    required this.scheduledAt,
    required this.durationMinutes,
  });

  factory MeetingItem.fromJson(Map<String, dynamic> json) => MeetingItem(
        id: json['id'] as String,
        title: json['title'] as String,
        googleMeetLink: json['google_meet_link'] as String,
        scheduledAt: DateTime.parse(json['scheduled_at'] as String),
        durationMinutes: json['duration_minutes'] as int? ?? 30,
      );

  bool get isUpcoming => scheduledAt.isAfter(DateTime.now().subtract(const Duration(minutes: 30)));
}

class MeetingsState {
  final bool isLoading;
  final String? errorMessage;
  final List<MeetingItem> meetings;

  const MeetingsState({this.isLoading = false, this.errorMessage, this.meetings = const []});

  /// The single soonest upcoming meeting — what the home screen card shows.
  MeetingItem? get nextMeeting {
    final upcoming = meetings.where((m) => m.isUpcoming).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  MeetingsState copyWith({bool? isLoading, String? errorMessage, List<MeetingItem>? meetings}) {
    return MeetingsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      meetings: meetings ?? this.meetings,
    );
  }
}

class MeetingsNotifier extends StateNotifier<MeetingsState> {
  MeetingsNotifier(this._ref) : super(const MeetingsState());
  final Ref _ref;

  Future<void> fetchMeetings() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/meetings');
      final list = (response.data['meetings'] as List)
          .map((j) => MeetingItem.fromJson(j as Map<String, dynamic>))
          .toList();
      state = state.copyWith(isLoading: false, meetings: list);
    } on DioException catch (e) {
      final msg = e.response?.data is Map && e.response?.data['error'] != null
          ? e.response!.data['error'] as String
          : 'Could not reach the server';
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }
}

final meetingsProvider = StateNotifierProvider<MeetingsNotifier, MeetingsState>((ref) {
  return MeetingsNotifier(ref);
});