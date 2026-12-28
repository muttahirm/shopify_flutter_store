import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../products/presentation/providers/cart_controller.dart';
import '../providers/customer_profile_providers.dart';
import 'customer_orders_page.dart';

class CustomerProfilePage extends ConsumerWidget {
  const CustomerProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final profile = ref.watch(customerProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: auth.isLoading
          ? const Center(child: CircularProgressIndicator())
          : profile.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Unable to load your profile.\n$error',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        ref.invalidate(authControllerProvider);
                        ref.invalidate(customerProfileProvider);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (customer) {
                if (customer == null) {
                  return Center(
                    child: FilledButton(
                      onPressed: () async {
                        await ref
                            .read(authControllerProvider.notifier)
                            .signIn();
                      },
                      child: const Text('Sign in / Register'),
                    ),
                  );
                }

                final name = [customer.firstName, customer.lastName]
                    .whereType<String>()
                    .where((part) => part.trim().isNotEmpty)
                    .join(' ');

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('Name'),
                      subtitle: Text(name.isEmpty ? 'Not provided' : name),
                    ),
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('Email'),
                      subtitle: Text(
                        (customer.email.isEmpty)
                            ? 'Not Provided'
                            : customer.email,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.receipt_long_outlined),
                      title: const Text('My orders'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CustomerOrdersPage(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign out'),
                      onPressed: () async {
                        final authController = ref.read(
                          authControllerProvider.notifier,
                        );
                        final cartController = ref.read(
                          cartControllerProvider.notifier,
                        );

                        final confirmed = await authController.signOut();

                        if (!context.mounted) return;

                        if (ref.read(authControllerProvider).hasError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Unable to sign out. Please try again.',
                              ),
                            ),
                          );
                          return;
                        }

                        final cleared = await cartController
                            .clearCustomerIdentity();

                        if (!context.mounted) return;

                        final message = !cleared
                            ? 'Signed out. Cart identity could not be cleared. '
                                  'Retry before checkout.'
                            : !confirmed
                            ? 'Signed out and cart identity cleared. '
                                  'Shopify browser logout could not be confirmed.'
                            : 'Signed out and cart identity cleared.';

                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(message)));
                      },
                    ),
                  ],
                );
              },
            ),
    );
  }
}
