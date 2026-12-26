import 'package:flutter_appauth/flutter_appauth.dart';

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
}
