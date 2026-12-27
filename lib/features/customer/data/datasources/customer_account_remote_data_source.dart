import 'package:dio/dio.dart';

import '../../../../core/config/shopify_config.dart';
import '../models/customer_profile_model.dart';
import '../models/customer_order_model.dart';

class CustomerAccountRemoteDataSource {
  final Dio _dio;
  String? _endpoint;

  CustomerAccountRemoteDataSource(this._dio);

  Future<String> _getEndpoint() async {
    final cached = _endpoint;
    if (cached != null) return cached;

    final response = await _dio.get<Map<String, dynamic>>(
      'https://${ShopifyConfig.storeDomain}'
      '/.well-known/customer-account-api',
    );

    final endpoint = response.data?['graphql_api'] as String?;
    final uri = endpoint == null ? null : Uri.tryParse(endpoint);

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException('Invalid Customer Account API endpoint.');
    }

    _endpoint = uri.toString();
    return _endpoint!;
  }

  Future<CustomerProfileModel> getCustomerProfile({
    required String accessToken,
  }) async {
    if (accessToken.trim().isEmpty) {
      throw StateError('A customer access token is required.');
    }

    final endpoint = await _getEndpoint();

    final response = await _dio.post<Map<String, dynamic>>(
      endpoint,
      options: Options(
        headers: {
          'Content-Type': 'application/json',
          'Authorization': accessToken,
        },
      ),
      data: {
        'query': '''
          query CustomerProfile {
            customer {
              id
              firstName
              lastName
              emailAddress {
                emailAddress
              }
            }
          }
        ''',
      },
    );

    final body = response.data;
    if (body == null) {
      throw const FormatException('Empty customer response.');
    }

    final errors = body['errors'] as List<dynamic>?;
    if (errors != null && errors.isNotEmpty) {
      final messages = errors
          .map((error) {
            return (error as Map<String, dynamic>)['message'] as String? ??
                'Unknown customer API error';
          })
          .join('; ');

      throw StateError(messages);
    }

    final data = body['data'] as Map<String, dynamic>?;
    final customer = data?['customer'] as Map<String, dynamic>?;

    if (customer == null) {
      throw StateError('Customer profile is unavailable.');
    }

    return CustomerProfileModel.fromJson(customer);
  }

  Future<CustomerOrdersPageModel> getOrders({
    required String accessToken,
    String? after,
    int first = 20,
  }) async {
    if (accessToken.trim().isEmpty) {
      throw StateError('A customer access token is required.');
    }

    if (first < 1 || first > 250) {
      throw ArgumentError.value(first, 'first', 'Must be 1–250.');
    }

    final endpoint = await _getEndpoint();

    final response = await _dio.post<Map<String, dynamic>>(
      endpoint,
      options: Options(
        headers: {
          'Content-Type': 'application/json',
          'Authorization': accessToken,
        },
      ),
      data: {
        'query': r'''
        query CustomerOrders($first: Int!, $after: String) {
          customer {
            orders(
              first: $first
              after: $after
              sortKey: PROCESSED_AT
              reverse: true
            ) {
              nodes {
                id
                name
                processedAt
                financialStatus
                fulfillmentStatus
                totalPrice {
                  amount
                  currencyCode
                }
              }
              pageInfo {
                hasNextPage
                endCursor
              }
            }
          }
        }
      ''',
        'variables': {'first': first, 'after': after},
      },
    );

    final body = response.data;
    if (body == null) {
      throw const FormatException('Empty orders response.');
    }

    final errors = body['errors'] as List<dynamic>?;
    if (errors != null && errors.isNotEmpty) {
      throw StateError('Unable to load order history.');
    }

    final data = body['data'] as Map<String, dynamic>?;
    final customer = data?['customer'] as Map<String, dynamic>?;
    final orders = customer?['orders'] as Map<String, dynamic>?;

    if (orders == null) {
      throw StateError('Customer order history is unavailable.');
    }

    return CustomerOrdersPageModel.fromJson(orders);
  }
}
