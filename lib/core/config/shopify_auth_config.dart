import 'shopify_config.dart';

// Authentication configuration for Shopify customer accounts.
class ShopifyAuthConfig {
  ShopifyAuthConfig._();

  // Public OAuth 2.0 client identifier, supplied with --dart-define.
  static const clientId = String.fromEnvironment('SHOPIFY_CUSTOMER_CLIENT_ID');

  // URL used by Shopify to return the user after authentication.
  static const redirectUrl = String.fromEnvironment(
    'SHOPIFY_CUSTOMER_REDIRECT_URL',
  );

  // OpenID Connect discovery document for the configured Shopify store.
  static String get discoveryUrl =>
      'https://${ShopifyConfig.storeDomain}'
      '/.well-known/openid-configuration';

  // Customer account permissions requested during authentication.
  static const scopes = [
    'openid',
    'email',
    'customer-account-api:full',
    // Optional Shopify and Customer Account API permissions.
    // 'profile',
    // 'read_products',
    // 'write_products',
    // 'read_customers',
    // 'write_customers',
    // 'read_orders',
    // 'write_orders',
  ];

  // Validate the shared store configuration and required OAuth values.
  static void validate() {
    if (ShopifyConfig.storeDomain.isEmpty ||
        clientId.isEmpty ||
        redirectUrl.isEmpty) {
      throw StateError(
        'Missing Shopify authentication configuration.'
        'Provide SHOPIFY_CLIENT_ID and '
        'SHOPIFY_REDIRECT_URI using --dart-define.',
      );
    }
  }
}
