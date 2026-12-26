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
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('You are signed in.'),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () async {
                          final remoteLogoutSucceeded = await ref
                              .read(authControllerProvider.notifier)
                              .signOut();

                          if (!context.mounted) return;

                          final current = ref.read(authControllerProvider);

                          final message = current.hasError
                              ? 'Unable to clear the saved session. Please retry.'
                              : remoteLogoutSucceeded
                              ? 'Signed out.'
                              : 'Signed out of this app. Shopify logout '
                                    'could not be confirmed.';

                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(message)));
                        },
                        child: const Text('Sign out'),
                      ),
                    ],
                  )
                : signInButton(),
          ),
        ),
      ),
    );
  }
}
