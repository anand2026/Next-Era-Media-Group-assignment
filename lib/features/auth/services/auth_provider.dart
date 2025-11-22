import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';
import '../models/user_model.dart';
import '../../../core/services/mock_mode.dart';
import '../../../core/services/mock_data.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StreamProvider<User?>((ref) {
  if (MockMode.enabled) {
    // In mock mode, return null (we'll handle auth differently)
    return Stream.value(null);
  }
  return ref.watch(authServiceProvider).authStateChanges;
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  if (MockMode.enabled) {
    return MockData.currentUser;
  }
  final authState = ref.watch(authStateProvider);
  return authState.whenData((user) async {
    if (user == null) return null;
    return await ref.read(authServiceProvider).getCurrentUserData();
  }).value;
});

class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AsyncValue.data(null)) {
    // Auto-login in mock mode
    if (MockMode.enabled) {
      state = AsyncValue.data(MockData.currentUser);
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    if (MockMode.enabled) {
      state = AsyncValue.data(MockData.currentUser);
      return;
    }
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _authService.signInWithEmail(email, password));
  }

  Future<void> signUpWithEmail(String email, String password, String name) async {
    if (MockMode.enabled) {
      state = AsyncValue.data(MockData.currentUser);
      return;
    }
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _authService.signUpWithEmail(email, password, name));
  }

  Future<void> signInWithGoogle() async {
    if (MockMode.enabled) {
      state = AsyncValue.data(MockData.currentUser);
      return;
    }
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _authService.signInWithGoogle());
  }

  Future<void> signOut() async {
    if (MockMode.enabled) {
      state = const AsyncValue.data(null);
      return;
    }
    await _authService.signOut();
    state = const AsyncValue.data(null);
  }

  Future<void> sendPasswordReset(String email) async {
    if (MockMode.enabled) return;
    await _authService.sendPasswordReset(email);
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});
