import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:shopify_flutter_store/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:shopify_flutter_store/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:shopify_flutter_store/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:shopify_flutter_store/features/auth/domain/entities/auth_session.dart';

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

void main() {
  late MockAuthLocalDataSource local;
  late MockAuthRemoteDataSource remote;
  late AuthRepositoryImpl repository;

  AuthSession makeSession({bool expired = false}) {
    return AuthSession(
      accessToken: 'test-access-token',
      idToken: 'test-id-token',
      expiresAt: expired
          ? DateTime.now().subtract(const Duration(minutes: 5))
          : DateTime.now().add(const Duration(hours: 1)),
    );
  }

  setUp(() {
    local = MockAuthLocalDataSource();
    remote = MockAuthRemoteDataSource();
    repository = AuthRepositoryImpl(remote, local);

    when(() => local.clearSession()).thenAnswer((_) async {});
  });

  test('restores a valid saved session', () async {
    final session = makeSession();

    when(() => local.readSession()).thenAnswer((_) async => session);

    final restored = await repository.restoreSession();

    expect(restored, same(session));
    verifyNever(() => local.clearSession());
  });

  test('returns null when no session is saved', () async {
    when(() => local.readSession()).thenAnswer((_) async => null);

    expect(await repository.restoreSession(), isNull);
    verifyNever(() => local.clearSession());
  });

  test('removes an expired session', () async {
    when(() => local.readSession())
        .thenAnswer((_) async => makeSession(expired: true));

    expect(await repository.restoreSession(), isNull);
    verify(() => local.clearSession()).called(1);
  });

  test('removes a session with unknown expiry', () async {
    when(() => local.readSession()).thenAnswer(
      (_) async => const AuthSession(accessToken: 'test-access-token'),
    );

    expect(await repository.restoreSession(), isNull);
    verify(() => local.clearSession()).called(1);
  });

  test('clears local session before Shopify logout', () async {
    when(() => local.readSession()).thenAnswer((_) async => makeSession());

    when(() => remote.signOut('test-id-token')).thenAnswer((_) async {});

    expect(await repository.signOut(), isTrue);

    verifyInOrder([
      () => local.readSession(),
      () => local.clearSession(),
      () => remote.signOut('test-id-token'),
    ]);
  });

  test('still clears local session when Shopify is unreachable', () async {
    when(() => local.readSession()).thenAnswer((_) async => makeSession());

    when(() => remote.signOut('test-id-token'))
        .thenAnswer((_) async => throw const SocketException('Offline'));

    expect(await repository.signOut(), isFalse);

    verify(() => local.clearSession()).called(1);
  });

  test('logout without a saved session succeeds locally', () async {
    when(() => local.readSession()).thenAnswer((_) async => null);

    expect(await repository.signOut(), isTrue);

    verify(() => local.clearSession()).called(1);
    verifyNever(() => remote.signOut(any()));
  });

  test('missing ID token prevents confirmed Shopify logout', () async {
    when(() => local.readSession()).thenAnswer(
      (_) async => AuthSession(
        accessToken: 'test-access-token',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      ),
    );

    expect(await repository.signOut(), isFalse);

    verify(() => local.clearSession()).called(1);
    verifyNever(() => remote.signOut(any()));
  });

  test('storage failure during restoration propagates', () async {
    when(() => local.readSession())
        .thenAnswer((_) async => throw StateError('Storage unavailable'));

    await expectLater(repository.restoreSession(), throwsA(isA<StateError>()));

    verifyNever(() => local.clearSession());
  });

  test('storage deletion failure prevents reporting logout success', () async {
    when(() => local.readSession()).thenAnswer((_) async => makeSession());

    when(() => local.clearSession())
        .thenAnswer((_) async => throw StateError('Storage unavailable'));

    await expectLater(repository.signOut(), throwsA(isA<StateError>()));

    verifyNever(() => remote.signOut(any()));
  });
}
