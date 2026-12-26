import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/auth_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  const AuthRepositoryImpl(this._remoteDataSource, this._localDataSource);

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
    final session = AuthSession(
      accessToken: response.accessToken!,
      refreshToken: response.refreshToken,
      idToken: response.idToken,
      expiresAt: response.accessTokenExpirationDateTime,
    );

    if (session.isExpired) {
      throw StateError('Shopify returned an expired access token.');
    }

    await _localDataSource.saveSession(session);

    return session;
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final session = await _localDataSource.readSession();

    if (session == null) return null;

    if (session.isExpired) {
      await _localDataSource.clearSession();
      return null;
    }

    return session;
  }

  @override
  Future<bool> signOut() async {
    final session = await _localDataSource.readSession();

    // Local logout succeeds independently of the network.
    await _localDataSource.clearSession();

    if (session == null) return true;

    final idToken = session.idToken;

    if (idToken == null || idToken.isEmpty) return false;

    try {
      await _remoteDataSource.signOut(idToken);
      return true;
    } catch (_) {
      return false;
    }
  }
}
