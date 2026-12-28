import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:shopify_flutter_store/core/config/shopify_config.dart';
import 'package:shopify_flutter_store/features/customer/data/datasources/customer_account_remote_data_source.dart';
import 'package:shopify_flutter_store/features/customer/data/models/customer_order_details_model.dart';

class MockDio extends Mock implements Dio {}

Map<String, dynamic> money(String amount) => {
  'amount': amount,
  'currencyCode': 'EUR',
};

Map<String, dynamic> item(String title) => {
  'title': title,
  'variantTitle': null,
  'quantity': 2,
  'totalPrice': money('10.00'),
};

Map<String, dynamic> orderJson({
  required List<Map<String, dynamic>> items,
  bool hasNextPage = false,
  String? cursor,
}) => {
  'id': 'order-1',
  'name': '#1001',
  'subtotal': money('20.00'),
  'totalShipping': money('5.00'),
  'totalTax': null,
  'totalPrice': money('25.00'),
  'lineItems': {
    'nodes': items,
    'pageInfo': {'hasNextPage': hasNextPage, 'endCursor': cursor},
  },
};

Response<Map<String, dynamic>> response(Map<String, dynamic> body) => Response(
  requestOptions: RequestOptions(path: '/graphql'),
  statusCode: 200,
  data: body,
);

void main() {
  const endpoint = 'https://example.com/customer/graphql';

  late MockDio dio;
  late CustomerAccountRemoteDataSource source;

  setUp(() {
    dio = MockDio();
    source = CustomerAccountRemoteDataSource(dio);

    when(
      () => dio.get<Map<String, dynamic>>(
        'https://${ShopifyConfig.storeDomain}'
        '/.well-known/customer-account-api',
      ),
    ).thenAnswer((_) async => response({'graphql_api': endpoint}));
  });

  test('parses purchased items, quantities, and totals', () {
    final json = orderJson(items: [item('Drawing book')]);
    final details = CustomerOrderDetailsModel.fromJson(json).toEntity();

    expect(details.id, 'order-1');
    expect(details.name, '#1001');

    final purchasedItem = details.items.single;
    expect(purchasedItem.title, 'Drawing book');
    expect(purchasedItem.variantTitle, isNull);
    expect(purchasedItem.quantity, 2);
    expect(purchasedItem.total.amount, '10.00');
    expect(purchasedItem.total.currencyCode, 'EUR');

    expect(details.subtotal?.amount, '20.00');
    expect(details.shipping.amount, '5.00');
    expect(details.tax, isNull);
    expect(details.total.amount, '25.00');

    expect(() => details.items.clear(), throwsUnsupportedError);
  });

  test('an unavailable order returns null', () async {
    when(
      () => dio.post<Map<String, dynamic>>(
        endpoint,
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => response({
        'data': {'order': null},
      }),
    );

    final details = await source.getOrderDetails(
      accessToken: 'test-token',
      orderId: 'order-1',
    );

    expect(details, isNull);
  });

  test('loads all item pages using the returned cursor', () async {
    final requestedCursors = <String?>[];

    when(
      () => dio.post<Map<String, dynamic>>(
        endpoint,
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenAnswer((invocation) async {
      final body = invocation.namedArguments[#data] as Map<String, dynamic>;
      final variables = body['variables'] as Map<String, dynamic>;
      final cursor = variables['after'] as String?;
      requestedCursors.add(cursor);

      expect(variables['id'], 'order-1');

      if (cursor == null) {
        return response({
          'data': {
            'order': orderJson(
              items: [item('Drawing book')],
              hasNextPage: true,
              cursor: 'page-1',
            ),
          },
        });
      }

      expect(cursor, 'page-1');

      return response({
        'data': {
          'order': orderJson(items: [item('Pencils')], cursor: 'page-2'),
        },
      });
    });

    final model = await source.getOrderDetails(
      accessToken: 'test-token',
      orderId: 'order-1',
    );

    final details = model!.toEntity();

    expect(requestedCursors, [null, 'page-1']);
    expect(details.items.map((item) => item.title), [
      'Drawing book',
      'Pencils',
    ]);

    // Shopify's order total is preserved, not summed per page.
    expect(details.total.amount, '25.00');
  });

  test('rejects repeated cursors instead of looping forever', () async {
    var requests = 0;

    when(
      () => dio.post<Map<String, dynamic>>(
        endpoint,
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenAnswer((_) async {
      requests++;

      // Prevent a broken implementation from hanging this test.
      if (requests > 2) {
        throw StateError('Pagination failed to stop.');
      }

      return response({
        'data': {
          'order': orderJson(
            items: [item('Pencils')],
            hasNextPage: true,
            cursor: 'same-cursor',
          ),
        },
      });
    });

    await expectLater(
      source.getOrderDetails(accessToken: 'test-token', orderId: 'order-1'),
      throwsA(isA<FormatException>()),
    );

    expect(requests, 2);
  });
}
