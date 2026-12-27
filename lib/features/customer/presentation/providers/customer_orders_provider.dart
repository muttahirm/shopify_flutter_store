import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/customer_order.dart';
import '../../domain/usecases/get_customer_orders.dart';
import 'customer_profile_providers.dart';

final getCustomerOrdersProvider = Provider<GetCustomerOrders>((ref) {
  return GetCustomerOrders(ref.watch(customerRepositoryProvider));
});

final customerOrdersProvider =
    AsyncNotifierProvider<CustomerOrdersController, CustomerOrdersState>(
      CustomerOrdersController.new,
    );

class CustomerOrdersState {
  final List<CustomerOrder> orders;
  final bool hasNextPage;
  final String? endCursor;
  final bool isLoadingMore;
  final String? loadMoreError;

  const CustomerOrdersState({
    required this.orders,
    required this.hasNextPage,
    required this.endCursor,
    this.isLoadingMore = false,
    this.loadMoreError,
  });
}

class CustomerOrdersController extends AsyncNotifier<CustomerOrdersState> {
  int _generation = 0;

  @override
  Future<CustomerOrdersState> build() async {
    _generation++;
    ref.onDispose(() => _generation++);

    // Rebuild when the signed-in customer changes.
    final authFuture = ref.watch(authControllerProvider.future);
    final restoreSession = ref.watch(restoreSessionProvider);
    final getOrders = ref.watch(getCustomerOrdersProvider);

    final auth = await authFuture;
    if (auth == null) {
      throw StateError('Sign in to view your orders.');
    }

    final session = await restoreSession();
    if (session == null) {
      throw StateError('Your session expired. Please sign in again.');
    }

    final page = await getOrders(accessToken: session.accessToken);

    return CustomerOrdersState(
      orders: page.orders,
      hasNextPage: page.hasNextPage,
      endCursor: page.endCursor,
    );
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;

    if (state.isLoading ||
        current == null ||
        current.isLoadingMore ||
        !current.hasNextPage) {
      return;
    }

    final cursor = current.endCursor;
    if (cursor == null) return;

    final generation = _generation;
    final restoreSession = ref.read(restoreSessionProvider);
    final getOrders = ref.read(getCustomerOrdersProvider);

    state = AsyncData(
      CustomerOrdersState(
        orders: current.orders,
        hasNextPage: current.hasNextPage,
        endCursor: cursor,
        isLoadingMore: true,
      ),
    );

    try {
      final session = await restoreSession();
      if (session == null) {
        throw StateError('Session expired.');
      }

      final page = await getOrders(
        accessToken: session.accessToken,
        after: cursor,
      );

      // Ignore results if authentication or the provider changed.
      if (generation != _generation) return;

      final existingIds = current.orders.map((order) => order.id).toSet();

      state = AsyncData(
        CustomerOrdersState(
          orders: List.unmodifiable([
            ...current.orders,
            ...page.orders.where((order) => existingIds.add(order.id)),
          ]),
          hasNextPage: page.hasNextPage,
          endCursor: page.endCursor,
        ),
      );
    } catch (_) {
      if (generation != _generation) return;

      // Preserve already loaded orders when pagination fails.
      state = AsyncData(
        CustomerOrdersState(
          orders: current.orders,
          hasNextPage: current.hasNextPage,
          endCursor: cursor,
          loadMoreError:
              'Unable to load more orders. Retry, or sign in again '
              'if your session expired.',
        ),
      );
    }
  }
}
