class ShopifyConfig {
  ShopifyConfig._();

  // Shopify store hostname, passed at build/run time with --dart-define.
  static const storeDomain = String.fromEnvironment('SHOPIFY_STORE_DOMAIN');

  // Public Storefront API token, passed at build/run time with --dart-define.
  static const storefrontToken = String.fromEnvironment(
    'SHOPIFY_STOREFRONT_TOKEN',
  );

  // Storefront GraphQL API version used for all Shopify requests.
  static const apiVersion = '2026-10';

  // Complete Storefront GraphQL endpoint for the configured Shopify store.
  static String get endpoint =>
      'https://$storeDomain/api/$apiVersion/graphql.json';

  // Ensure required credentials and the store domain are valid before use.
  static void validate() {
    if (storeDomain.isEmpty || storefrontToken.isEmpty) {
      throw StateError(
        'Provide SHOPIFY_STORE_DOMAIN and '
        'SHOPIFY_STOREFRONT_TOKEN using --dart-define.',
      );
    }

    final uri = Uri.tryParse('https://$storeDomain');

    if (uri == null ||
        uri.host != storeDomain ||
        !storeDomain.endsWith('.myshopify.com')) {
      throw StateError(
        'SHOPIFY_STORE_DOMAIN must look like '
        'your-store.myshopify.com, without https:// or a path.',
      );
    }
  }
}
