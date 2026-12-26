import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:dio/dio.dart';

import '../../../../core/config/shopify_auth_config.dart';

class AuthRemoteDataSource {
  final FlutterAppAuth _appAuth;

  const AuthRemoteDataSource(this._appAuth);

  Future<AuthorizationTokenResponse?> signIn() async {
    ShopifyAuthConfig.validate();

    final response = await _appAuth.authorizeAndExchangeCode(
      AuthorizationTokenRequest(
        ShopifyAuthConfig.clientId,
        ShopifyAuthConfig.redirectUrl,
        discoveryUrl: ShopifyAuthConfig.discoveryUrl,
        scopes: ShopifyAuthConfig.scopes,
      ),
    );

    if (response.accessToken == null || response.accessToken!.isEmpty) {
      throw Exception('Failed to obtain access token from Shopify.');
    }
    return response;
  }

  Future<void> signOut(String idToken) async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    try {
      final discovery = await dio.get<Map<String, dynamic>>(
        ShopifyAuthConfig.discoveryUrl,
      );

      final endpoint = discovery.data?['end_session_endpoint'] as String?;

      final uri = endpoint == null ? null : Uri.tryParse(endpoint);

      if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
        throw StateError('Missing or invalid Shopify logout endpoint.');
      }

      final response = await dio.get<void>(
        uri.toString(),
        queryParameters: {'id_token_hint': idToken},
        options: Options(followRedirects: false),
      );

      if (response.statusCode != 200) {
        throw StateError('Shopify logout did not complete.');
      }
    } finally {
      dio.close();
    }
  }
}
