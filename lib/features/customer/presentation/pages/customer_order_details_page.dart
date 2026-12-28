import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/customer_order_details.dart';
import '../providers/customer_order_details_provider.dart';

class CustomerOrderDetailsPage extends ConsumerWidget {
  final String orderId;

  const CustomerOrderDetailsPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = customerOrderDetailsProvider(orderId);
    final details = ref.watch(provider);

    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: details.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Unable to load this order.\n'
                'Check your connection and sign-in.',
                textAlign: TextAlign.center,
              ),
              FilledButton(
                onPressed: () => ref.invalidate(provider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (order) {
          if (order == null) {
            return const Center(child: Text('This order is unavailable.'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                order.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              for (final item in order.items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.title),
                  subtitle: Text(
                    [
                      if (item.variantTitle?.isNotEmpty == true)
                        item.variantTitle!,
                      'Quantity: ${item.quantity}',
                    ].join('\n'),
                  ),
                  trailing: Text(_money(item.total)),
                ),
              const Divider(),
              if (order.subtotal != null) _total('Subtotal', order.subtotal!),
              _total('Shipping', order.shipping),
              if (order.tax != null) _total('Tax', order.tax!),
              _total('Total', order.total),
            ],
          );
        },
      ),
    );
  }

  static String _money(OrderMoney money) =>
      '${money.amount} ${money.currencyCode}';

  static Widget _total(String label, OrderMoney money) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: Text(_money(money)),
  );
}
