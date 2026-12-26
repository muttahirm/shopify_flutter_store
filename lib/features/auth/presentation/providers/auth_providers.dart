import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final appAuth = FlutterAppAuth();
  return AuthRemoteDataSource(appAuth);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});

final signInProvider = Provider<SignIn>((ref) {
  return SignIn(ref.watch(authRepositoryProvider));
});

class AuthController extends AsyncNotifier<AuthSession?> {
  @override
  AuthSession? build() => null;

  Future<void> signIn() async {
    if (state.isLoading) return;

    final singIn = ref.read(signInProvider);
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => singIn());
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSession?>(AuthController.new);
