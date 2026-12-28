import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/customer_orders_provider.dart';
import 'customer_order_details_page.dart';

class CustomerOrdersPage extends ConsumerWidget {
  const CustomerOrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(customerOrdersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Unable to load orders.\n'
                'Check your connection and that you are signed in.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  ref.invalidate(customerOrdersProvider);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(customerOrdersProvider);
            await ref.read(customerOrdersProvider.future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (data.orders.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No orders yet.', textAlign: TextAlign.center),
                ),
              for (final order in data.orders)
                Card(
                  child: ListTile(
                    title: Text(order.name),
                    subtitle: Text(
                      '${order.processedAt.toLocal().toString().split(' ').first}'
                      '\nPayment: '
                      '${_status(order.financialStatus ?? 'UNKNOWN')}'
                      '\nDelivery: ${_status(order.fulfillmentStatus)}',
                    ),
                    trailing: Text(
                      '${order.totalAmount} ${order.currencyCode}',
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              CustomerOrderDetailsPage(orderId: order.id),
                        ),
                      );
                    },
                  ),
                ),
              if (data.loadMoreError != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(data.loadMoreError!, textAlign: TextAlign.center),
                ),
              if (data.hasNextPage)
                Center(
                  child: data.isLoadingMore
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        )
                      : TextButton(
                          onPressed: () async {
                            await ref
                                .read(customerOrdersProvider.notifier)
                                .loadMore();
                          },
                          child: Text(
                            data.loadMoreError == null
                                ? 'Load more'
                                : 'Retry loading more',
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _status(String value) {
    return value.replaceAll('_', ' ').toLowerCase();
  }
}
