import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/customer_providers.dart';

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
                  ],
                );
              },
            ),
    );
  }
}
