import 'package:flutter_test/flutter_test.dart';

import 'package:shopify_flutter_store/features/auth/domain/entities/auth_session.dart';

void main() {
  test('accepts a session with sufficient remaining lifetime', () {
    final session = AuthSession(
      accessToken: 'test-token',
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
    );

    expect(session.isExpired, isFalse);
  });

  test('rejects expired, nearly expired, and unknown expiry', () {
    final now = DateTime.now();

    for (final expiry in <DateTime?>[
      now.subtract(const Duration(minutes: 1)),
      now.add(const Duration(seconds: 30)),
      null,
    ]) {
      expect(
        AuthSession(accessToken: 'test-token', expiresAt: expiry).isExpired,
        isTrue,
      );
    }
  });
}
