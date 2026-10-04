import '../models/user_model.dart';

class AuthState {
  final bool isLoading;
  final bool isRestoring;
  final String? errorMessage;
  final AuthUser? user;
  final String? accessToken;

  const AuthState({
    this.isLoading = false,
    this.isRestoring = true,
    this.errorMessage,
    this.user,
    this.accessToken,
  });

  bool get isAuthenticated => user != null && accessToken != null;

  AuthState copyWith({
    bool? isLoading,
    bool? isRestoring,
    String? errorMessage,
    AuthUser? user,
    String? accessToken,
  }) {
    return AuthState(
      isLoading: isLoading ?? false,
      isRestoring: isRestoring ?? this.isRestoring,
      errorMessage: errorMessage,
      user: user ?? this.user,
      accessToken: accessToken ?? this.accessToken,
    );
  }
}