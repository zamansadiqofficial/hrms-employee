// ignore_for_file: use_null_aware_elements

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';
import '../models/profile_model.dart';
import 'profile_state.dart';


class NewEmployeeCredentials {
  final String employeeId;
  final String email;
  final String temporaryPassword;
  NewEmployeeCredentials({required this.employeeId, required this.email, required this.temporaryPassword});
}


class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier(this._ref) : super(const ProfileState());
  final Ref _ref;

  Future<void> fetchProfile() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/employees/me');
      state = state.copyWith(
        isLoading: false,
        profile: MyProfile.fromJson(response.data['profile'] as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractError(e));
    }
  }

  /// Returns null on success, or an error message.
  Future<String?> updateProfile({
    String? fullName,
    String? phone,
    String? address,
    String? dateOfBirth,
    String? country,
    String? state1,
    String? city,
  }) async {
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.patch('/employees/me', data: {
        if (fullName != null && fullName.isNotEmpty) 'fullName': fullName,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
        if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
        if (country != null) 'country': country,
        if (state1 != null) 'state': state1,
        if (city != null) 'city': city,
      });
      await fetchProfile();
      state = state.copyWith(isSaving: false);
      return null;
    } on DioException catch (e) {
      final msg = _extractError(e);
      state = state.copyWith(isSaving: false, errorMessage: msg);
      return msg;
    }
  }

  Future<String?> uploadAvatar(List<int> imageBytes, String fileExt) async {
    state = state.copyWith(isUploadingAvatar: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.post('/employees/me/avatar', data: {
        'imageBase64': base64Encode(imageBytes),
        'fileExt': fileExt,
      });
      await fetchProfile();
      state = state.copyWith(isUploadingAvatar: false);
      return null;
    } on DioException catch (e) {
      final msg = _extractError(e);
      state = state.copyWith(isUploadingAvatar: false, errorMessage: msg);
      return msg;
    }
  }

  String _extractError(DioException e) {
    if (e.response?.data is Map && e.response?.data['error'] != null) {
      return e.response!.data['error'] as String;
    }
    return 'Could not reach the server';
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(ref);
});