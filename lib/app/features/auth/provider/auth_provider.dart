import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/api/api_client.dart';
import '../models/user_model.dart';
import 'auth_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

const _kAccessTokenKey = 'auth_access_token';
const _kRefreshTokenKey = 'auth_refresh_token';





final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._apiClient) : super(const AuthState()) {
    _restoreSession();
  }

  final ApiClient _apiClient;

  Future<void> _restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedRefreshToken = prefs.getString(_kRefreshTokenKey);

      if (savedRefreshToken == null) {
        state = state.copyWith(isRestoring: false);
        return;
      }

      final response = await _apiClient.dio.post(
        '/auth/refresh',
        data: {'refreshToken': savedRefreshToken},
      );
      final data = response.data as Map<String, dynamic>;
      final newAccessToken = data['accessToken'] as String;
      final newRefreshToken = data['refreshToken'] as String;

      final userFromToken = _decodeUserFromJwt(newAccessToken);

      await _persistTokens(newAccessToken, newRefreshToken);
      _apiClient.setAccessToken(newAccessToken);

      state = AuthState(
        isRestoring: false,
        accessToken: newAccessToken,
        user: userFromToken,
      );
    } catch (_) {
      await _clearPersistedTokens();
      state = state.copyWith(isRestoring: false);
    }
  }

  AuthUser? _decodeUserFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final json = _base64UrlDecode(parts[1]);
      return AuthUser(
        id: json['sub'] as String,
        companyId: json['company_id'] as String?,
        role: json['role'] as String,
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _base64UrlDecode(String input) {
    var output = input.replaceAll('-', '+').replaceAll('_', '/');
    switch (output.length % 4) {
      case 2:
        output += '==';
        break;
      case 3:
        output += '=';
        break;
    }
    final decodedString = utf8.decode(base64Decode(output));
    return jsonDecode(decodedString) as Map<String, dynamic>;
  }

  Future<void> _persistTokens(String accessToken, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAccessTokenKey, accessToken);
    await prefs.setString(_kRefreshTokenKey, refreshToken);
  }

  Future<void> _clearPersistedTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAccessTokenKey);
    await prefs.remove(_kRefreshTokenKey);
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _apiClient.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;
      final accessToken = data['accessToken'] as String;
      final refreshToken = data['refreshToken'] as String;
      final userJson = data['user'] as Map<String, dynamic>;

      await _persistTokens(accessToken, refreshToken);
      await sb.Supabase.instance.client.auth.signInWithPassword(email: email, password: password);
      _apiClient.setAccessToken(accessToken);

      state = AuthState(
        isLoading: false,
        isRestoring: false,
        accessToken: accessToken,
        user: AuthUser(
          id: userJson['id'] as String,
          companyId: userJson['companyId'] as String?,
          role: userJson['role'] as String,
        ),
      );
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map
          ? (e.response?.data['error'] as String?)
          : null;
      state = AuthState(
        isLoading: false,
        isRestoring: false,
        errorMessage: serverMessage ?? 'Could not reach the server. Is the backend running?',
      );
    } catch (e) {
      state = AuthState(isLoading: false, isRestoring: false, errorMessage: 'Unexpected error: $e');
    }
  }

  Future<void> logout() async {
    await _clearPersistedTokens();
    _apiClient.setAccessToken(null);
    await sb.Supabase.instance.client.auth.signOut();
    state = const AuthState(isRestoring: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthNotifier(apiClient);
});