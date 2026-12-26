import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_providers.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    Widget signInButton() {
      return FilledButton(
        onPressed: () {
          ref.read(authControllerProvider.notifier).signIn();
        },
        child: const Text('Continue with Shopify'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Your account')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: auth.when(
            loading: () => const CircularProgressIndicator(),
            error: (error, stackTrace) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Sign-in was cancelled or could not complete.'),
                const SizedBox(height: 16),
                signInButton(),
              ],
            ),
            data: (session) => session != null
                ? const Text('You are signed in.')
                : signInButton(),
          ),
        ),
      ),
    );
  }
}
