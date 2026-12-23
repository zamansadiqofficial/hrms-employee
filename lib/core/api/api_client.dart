// ignore_for_file: non_constant_identifier_names

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kAccessTokenKey = 'auth_access_token';
const _kRefreshTokenKey = 'auth_refresh_token';

class ApiClient {
  ApiClient()
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          final isUnauthorized = error.response?.statusCode == 401;
          final isRefreshCallItself = error.requestOptions.path.contains(
            '/auth/refresh',
          );
          final alreadyRetried = error.requestOptions.extra['retried'] == true;

          if (!isUnauthorized || isRefreshCallItself || alreadyRetried) {
            return handler.next(error);
          }

          try {
            final prefs = await SharedPreferences.getInstance();
            final savedRefreshToken = prefs.getString(_kRefreshTokenKey);
            if (savedRefreshToken == null) {
              throw Exception('No refresh token saved');
            }

            // Use a bare Dio instance for the refresh call itself, so it
            // doesn't recursively trigger this same interceptor.
            final plainDio = Dio(BaseOptions(baseUrl: baseUrl));
            final refreshResponse = await plainDio.post(
              '/auth/refresh',
              data: {'refreshToken': savedRefreshToken},
            );
            final newAccessToken =
                refreshResponse.data['accessToken'] as String;
            final newRefreshToken =
                refreshResponse.data['refreshToken'] as String;

            await prefs.setString(_kAccessTokenKey, newAccessToken);
            await prefs.setString(_kRefreshTokenKey, newRefreshToken);
            setAccessToken(newAccessToken);

            // Retry the original request with the new token, marked so we
            // never loop infinitely if it somehow 401s again.
            final retryOptions = error.requestOptions;
            retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
            retryOptions.extra['retried'] = true;
            final retryResponse = await dio.fetch(retryOptions);
            return handler.resolve(retryResponse);
          } catch (_) {
            await prefs_clearTokens();
            onSessionExpired?.call();
            return handler.next(error);
          }
        },
      ),
    );
  }

  static const String baseUrl =
      'https://hrms-backend-apis-production.up.railway.app/api';

  final Dio dio;

  void Function()? onSessionExpired;

  void setAccessToken(String? token) {
    if (token == null) {
      dio.options.headers.remove('Authorization');
    } else {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<void> prefs_clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAccessTokenKey);
    await prefs.remove(_kRefreshTokenKey);
  }
}
