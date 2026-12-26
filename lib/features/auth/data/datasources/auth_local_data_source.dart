import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/config/shopify_auth_config.dart';
import '../../../../core/config/shopify_config.dart';
import '../../domain/entities/auth_session.dart';

class AuthLocalDataSource {
  final FlutterSecureStorage _storage;

  const AuthLocalDataSource(this._storage);

  String get _key =>
      'shopify_auth:${ShopifyConfig.storeDomain}:'
      '${ShopifyAuthConfig.clientId}';

  Future<void> saveSession(AuthSession session) {
    return _storage.write(
      key: _key,
      value: jsonEncode({
        'accessToken': session.accessToken,
        'refreshToken': session.refreshToken,
        'idToken': session.idToken,
        'expiresAt': session.expiresAt?.toUtc().toIso8601String(),
      }),
    );
  }

  Future<AuthSession?> readSession() async {
    final value = await _storage.read(key: _key);

    if (value == null) return null;

    try {
      final json = jsonDecode(value) as Map<String, dynamic>;

      return AuthSession(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String?,
        idToken: json['idToken'] as String?,
        expiresAt: json['expiresAt'] == null
            ? null
            : DateTime.parse(json['expiresAt'] as String),
      );
    } on FormatException {
      await clearSession();
      return null;
    } on TypeError {
      await clearSession();
      return null;
    }
  }

  Future<void> clearSession() {
    return _storage.delete(key: _key);
  }
}
