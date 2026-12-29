import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:shopify_flutter_store/features/auth/domain/entities/auth_session.dart';
import 'package:shopify_flutter_store/features/auth/domain/usecases/restore_session.dart';
import 'package:shopify_flutter_store/features/auth/presentation/providers/auth_providers.dart';
import 'package:shopify_flutter_store/features/customer/domain/entities/customer_order.dart';
import 'package:shopify_flutter_store/features/customer/domain/usecases/get_customer_orders.dart';
import 'package:shopify_flutter_store/features/customer/presentation/providers/customer_orders_provider.dart';

class MockGetCustomerOrders extends Mock implements GetCustomerOrders {}

class MockRestoreSession extends Mock implements RestoreSession {}

AuthSession validSession() => AuthSession(
  accessToken: 'test-token',
  expiresAt: DateTime.now().add(const Duration(hours: 1)),
);

class SignedInAuthController extends AuthController {
  @override
  Future<AuthSession?> build() async => validSession();
}

CustomerOrder order(String id) => CustomerOrder(
  id: id,
  name: '#$id',
  processedAt: DateTime.utc(2026, 12, 1),
  totalAmount: '20.00',
  currencyCode: 'EUR',
  financialStatus: 'PAID',
  fulfillmentStatus: 'UNFULFILLED',
);

void main() {
  late MockGetCustomerOrders getOrders;
  late MockRestoreSession restoreSession;
  late ProviderContainer container;

  setUp(() {
    getOrders = MockGetCustomerOrders();
    restoreSession = MockRestoreSession();

    when(() => restoreSession()).thenAnswer((_) async => validSession());

    container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        authControllerProvider.overrideWith(SignedInAuthController.new),
        restoreSessionProvider.overrideWithValue(restoreSession),
        getCustomerOrdersProvider.overrideWithValue(getOrders),
      ],
    );

    // container = ProviderContainer(
    //   overrides: [
    //     authControllerProvider.overrideWith(SignedInAuthController.new),
    //     restoreSessionProvider.overrideWithValue(restoreSession),
    //     getCustomerOrdersProvider.overrideWithValue(getOrders),
    //   ],
    // );
  });

  tearDown(() {
    container.dispose();
  });

  test('empty history returns an empty list', () async {
    when(() => getOrders(accessToken: 'test-token')).thenAnswer(
      (_) async => const CustomerOrdersPage(
        orders: [],
        hasNextPage: false,
        endCursor: null,
      ),
    );

    final result = await container.read(customerOrdersProvider.future);

    expect(result.orders, isEmpty);
    expect(result.hasNextPage, isFalse);
  });

  test('pagination passes the cursor and avoids duplicate orders', () async {
    when(() => getOrders(accessToken: 'test-token')).thenAnswer(
      (_) async => CustomerOrdersPage(
        orders: [order('1')],
        hasNextPage: true,
        endCursor: 'cursor-1',
      ),
    );

    when(() => getOrders(accessToken: 'test-token', after: 'cursor-1'))
        .thenAnswer(
          (_) async => CustomerOrdersPage(
            orders: [order('1'), order('2')],
            hasNextPage: false,
            endCursor: 'cursor-2',
          ),
        );

    await container.read(customerOrdersProvider.future);
    final controller = container.read(customerOrdersProvider.notifier);

    await controller.loadMore();

    final result = container.read(customerOrdersProvider).requireValue;

    expect(result.orders.map((item) => item.id), ['1', '2']);
    expect(result.hasNextPage, isFalse);
    expect(result.isLoadingMore, isFalse);

    // Reaching the final page prevents another request.
    await controller.loadMore();

    verify(() => getOrders(accessToken: 'test-token', after: 'cursor-1'))
        .called(1);
  });

  test('expired session prevents an initial API request', () async {
    // RestoreSession returns null when the saved session has expired.
    when(() => restoreSession()).thenAnswer((_) async => null);

    await expectLater(
      container.read(customerOrdersProvider.future),
      throwsA(isA<StateError>()),
    );

    verifyNever(() => getOrders(accessToken: any(named: 'accessToken')));
  });

  test('initial network failure produces an error state', () async {
    when(() => getOrders(accessToken: 'test-token'))
        .thenAnswer((_) async => throw Exception('Network unavailable'));

    await expectLater(
      container.read(customerOrdersProvider.future),
      throwsA(isA<Exception>()),
    );

    expect(container.read(customerOrdersProvider).hasError, isTrue);
  });

  test('pagination failure preserves orders and supports retry', () async {
    when(() => getOrders(accessToken: 'test-token')).thenAnswer(
      (_) async => CustomerOrdersPage(
        orders: [order('1')],
        hasNextPage: true,
        endCursor: 'cursor-1',
      ),
    );

    when(() => getOrders(accessToken: 'test-token', after: 'cursor-1'))
        .thenAnswer((_) async => throw Exception('Network unavailable'));

    await container.read(customerOrdersProvider.future);
    final controller = container.read(customerOrdersProvider.notifier);

    await controller.loadMore();

    var result = container.read(customerOrdersProvider).requireValue;

    expect(result.orders.single.id, '1');
    expect(result.endCursor, 'cursor-1');
    expect(result.loadMoreError, isNotNull);
    expect(result.isLoadingMore, isFalse);

    // Restore connectivity and retry the same cursor.
    when(() => getOrders(accessToken: 'test-token', after: 'cursor-1'))
        .thenAnswer(
          (_) async => CustomerOrdersPage(
            orders: [order('2')],
            hasNextPage: false,
            endCursor: 'cursor-2',
          ),
        );

    await controller.loadMore();

    result = container.read(customerOrdersProvider).requireValue;

    expect(result.orders.map((item) => item.id), ['1', '2']);
    expect(result.loadMoreError, isNull);
  });
}
