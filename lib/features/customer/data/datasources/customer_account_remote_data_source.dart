import 'package:dio/dio.dart';

import '../../../../core/config/shopify_config.dart';
import '../models/customer_profile_model.dart';
import '../models/customer_order_model.dart';
import '../models/customer_order_details_model.dart';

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

  Future<CustomerOrderDetailsModel?> getOrderDetails({
    required String accessToken,
    required String orderId,
  }) async {
    if (accessToken.trim().isEmpty || orderId.trim().isEmpty) {
      throw ArgumentError('Access token and order ID are required.');
    }

    final endpoint = await _getEndpoint();
    final items = <dynamic>[];
    final seenCursors = <String>{};
    String? after;

    while (true) {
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
          query OrderDetails($id: ID!, $after: String) {
            order(id: $id) {
              id
              name
              subtotal { amount currencyCode }
              totalShipping { amount currencyCode }
              totalTax { amount currencyCode }
              totalPrice { amount currencyCode }
              lineItems(first: 100, after: $after) {
                nodes {
                  title
                  variantTitle
                  quantity
                  totalPrice { amount currencyCode }
                }
                pageInfo { hasNextPage endCursor }
              }
            }
          }
        ''',
          'variables': {'id': orderId, 'after': after},
        },
      );

      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty order response.');
      }

      final errors = body['errors'] as List<dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        throw StateError('Unable to load order details.');
      }

      final data = body['data'] as Map<String, dynamic>?;
      if (data == null || !data.containsKey('order')) {
        throw const FormatException('Invalid order response.');
      }

      final order = data['order'] as Map<String, dynamic>?;
      if (order == null) return null;

      final lines = order['lineItems'] as Map<String, dynamic>;
      items.addAll(lines['nodes'] as List<dynamic>);

      final pageInfo = lines['pageInfo'] as Map<String, dynamic>;

      if (pageInfo['hasNextPage'] == false) {
        return CustomerOrderDetailsModel.fromJson({
          ...order,
          'lineItems': {'nodes': items},
        });
      }

      final cursor = pageInfo['endCursor'] as String?;
      if (cursor == null || !seenCursors.add(cursor)) {
        throw const FormatException('Invalid order item pagination.');
      }

      after = cursor;
    }
  }
}
