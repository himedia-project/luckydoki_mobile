import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/token_storage.dart';
import '../../models/member_model.dart';
import '../../repositories/auth_repository.dart';

class AuthState {
  const AuthState({
    this.isInitialized = false,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.profile,
    this.error,
  });

  final bool isInitialized;
  final bool isLoading;
  final bool isAuthenticated;
  final MemberProfile? profile;
  final String? error;

  AuthState copyWith({
    bool? isInitialized,
    bool? isLoading,
    bool? isAuthenticated,
    MemberProfile? profile,
    bool clearProfile = false,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      isInitialized: isInitialized ?? this.isInitialized,
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      profile: clearProfile ? null : (profile ?? this.profile),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final notifier = AuthNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(tokenStorageProvider),
  );
  ref.listen<int>(sessionExpiredSignalProvider, (_, _) {
    notifier.handleSessionExpired();
  });
  return notifier;
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repo, this._storage) : super(const AuthState()) {
    restoreSession();
  }

  final AuthRepository _repo;
  final TokenStorage _storage;

  Future<void> restoreSession() async {
    try {
      final token = await _storage.readAccessToken();
      if (token == null || token.isEmpty) {
        state = state.copyWith(isInitialized: true, isAuthenticated: false);
        return;
      }
      final profile = await _repo.getMyProfile();
      if (profile.email.isEmpty) {
        await _storage.clearAll();
        state = state.copyWith(
          isInitialized: true,
          isAuthenticated: false,
          clearProfile: true,
        );
        return;
      }
      state = state.copyWith(
        isInitialized: true,
        isAuthenticated: true,
        profile: profile,
        clearError: true,
      );
    } catch (_) {
      state = state.copyWith(
        isInitialized: true,
        isAuthenticated: false,
        clearProfile: true,
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _repo.login(email.trim(), password);
      await _storage.saveSession(
        accessToken: res.accessToken,
        refreshToken: res.refreshToken,
        email: res.email,
        nickName: res.nickName,
        roles: res.roles,
      );
      final profile = await _repo.getMyProfile();
      state = state.copyWith(
        isInitialized: true,
        isLoading: false,
        isAuthenticated: true,
        profile: profile,
        clearError: true,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: extractApiError(e, '이메일 또는 비밀번호가 올바르지 않습니다.'),
      );
      return false;
    }
  }

  Future<void> refreshProfile() async {
    if (!state.isAuthenticated) return;
    try {
      final profile = await _repo.getMyProfile();
      if (profile.email.isNotEmpty) {
        state = state.copyWith(profile: profile);
      }
    } catch (_) {}
  }

  Future<void> logout() async {
    try {
      await _repo.logout();
    } catch (_) {}
    await _storage.clearAll();
    state = const AuthState(isInitialized: true, isAuthenticated: false);
  }

  void handleSessionExpired() {
    state = const AuthState(
      isInitialized: true,
      isAuthenticated: false,
      error: '세션이 만료되었습니다. 다시 로그인해주세요.',
    );
  }
}
