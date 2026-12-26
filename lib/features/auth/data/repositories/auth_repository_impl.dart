import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  const AuthRepositoryImpl(this._remoteDataSource);

  @override
  Future<AuthSession> signIn() async {
    final response = await _remoteDataSource.signIn();

    if (response == null) {
      throw StateError('Sign-in did not return a response.');
    }

    final accessToken = response.accessToken;

    if (accessToken == null || accessToken.isEmpty) {
      throw StateError('Shopify did not return an access token.');
    }

    // The remote data source already validates the access token.
    return AuthSession(
      accessToken: response.accessToken!,
      refreshToken: response.refreshToken,
      idToken: response.idToken,
      expiresAt: response.accessTokenExpirationDateTime,
    );
  }
}
