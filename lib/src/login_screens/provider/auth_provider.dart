import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_practice/core/firebase_providers.dart';
import 'package:firebase_practice/src/login_screens/data/auth_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';




final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(firebaseAuthProvider)),
);

// Emits User? whenever login state changes
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

// Handles button actions and holds loading / error state
class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref
        .read(authRepositoryProvider)
        .signIn(email: email, password: password));
  }

  Future<void> signUp(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref
        .read(authRepositoryProvider)
        .signUp(email: email, password: password));
  }

    Future<void> resetPassword(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref
        .read(authRepositoryProvider)
        .sendPasswordReset(email));
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
  }

  Future<void> signInWithGoogle() async {
  state = const AsyncLoading();
  state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signInWithGoogle());
}
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);