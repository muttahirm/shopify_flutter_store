import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in.dart';

import '../../data/datasources/auth_local_data_source.dart';
import '../../domain/usecases/restore_session.dart';
import '../../domain/usecases/sign_out.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final appAuth = FlutterAppAuth();
  return AuthRemoteDataSource(appAuth);
});
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSource(const FlutterSecureStorage());
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(authLocalDataSourceProvider),
  );
});

final signInProvider = Provider<SignIn>((ref) {
  return SignIn(ref.watch(authRepositoryProvider));
});

final restoreSessionProvider = Provider<RestoreSession>((ref) {
  return RestoreSession(ref.watch(authRepositoryProvider));
});

final signOutProvider = Provider<SignOut>((ref) {
  return SignOut(ref.watch(authRepositoryProvider));
});

class AuthController extends AsyncNotifier<AuthSession?> {
  Timer? _expiryTimer;
  @override
  Future<AuthSession?> build() async {
    ref.onDispose(() => _expiryTimer?.cancel());

    final session = await ref.read(restoreSessionProvider)();
    _scheduleExpiry(session);

    return session;
  }

  Future<void> signIn() async {
    if (state.isLoading) return;

    _expiryTimer?.cancel();

    final signIn = ref.read(signInProvider);

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await signIn();
      _scheduleExpiry(session);
      return session;
    });
  }

  Future<bool> signOut() async {
    if (state.isLoading) return false;

    _expiryTimer?.cancel();

    final signOut = ref.read(signOutProvider);

    state = const AsyncLoading();

    try {
      final remoteLogoutSucceeded = await signOut();
      state = const AsyncData(null);
      return remoteLogoutSucceeded;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  void _scheduleExpiry(AuthSession? session) {
    _expiryTimer?.cancel();

    if (session == null) return;

    final expiresAt = session.expiresAt;
    if (expiresAt == null) return;

    final duration = expiresAt
        .subtract(const Duration(seconds: 60))
        .difference(DateTime.now());

    _expiryTimer = Timer(
      duration.isNegative ? Duration.zero : duration,
      () async {
        state = const AsyncLoading();

        state = await AsyncValue.guard(
          () => ref.read(restoreSessionProvider)(),
        );
      },
    );
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSession?>(AuthController.new);
