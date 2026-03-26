import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository.dart';

// ── State ─────────────────────────────────────────────────

enum AuthStatus { initial, loading, authenticated, error }

class AuthState {
  final AuthStatus status;
  final String? error;
  final String? token;

  const AuthState({
    this.status = AuthStatus.initial,
    this.error,
    this.token,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? error,
    String? token,
  }) =>
      AuthState(
        status: status ?? this.status,
        error: error ?? this.error,
        token: token ?? this.token,
      );
}

// ── Notifier ──────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;

  AuthNotifier(this._repo) : super(const AuthState()) {
    _checkSession();
  }

  Future<void> _checkSession() async {
    final loggedIn = await _repo.isLoggedIn();
    if (loggedIn) {
      final token = await _repo.getToken();
      state = state.copyWith(
        status: AuthStatus.authenticated,
        token: token,
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final model = await _repo.login(email, password);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        token: model.token,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState(status: AuthStatus.initial);
  }
}

// ── Providers ─────────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>(
      (_) => AuthRepository(),
);

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
      (ref) => AuthNotifier(ref.read(authRepositoryProvider)),
);