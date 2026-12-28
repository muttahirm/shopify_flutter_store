import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/customer_order_details.dart';
import '../../domain/usecases/get_customer_order_details.dart';
import 'customer_profile_providers.dart';

final getCustomerOrderDetailsProvider = Provider<GetCustomerOrderDetails>((
  ref,
) {
  return GetCustomerOrderDetails(ref.watch(customerRepositoryProvider));
});

final customerOrderDetailsProvider = FutureProvider.autoDispose
    .family<CustomerOrderDetails?, String>((ref, orderId) async {
      final authFuture = ref.watch(authControllerProvider.future);
      final restoreSession = ref.watch(restoreSessionProvider);
      final getDetails = ref.watch(getCustomerOrderDetailsProvider);

      if (await authFuture == null) {
        throw StateError('Sign in to view this order.');
      }

      final session = await restoreSession();
      if (session == null) {
        throw StateError('Your session expired. Please sign in again.');
      }

      return getDetails(accessToken: session.accessToken, orderId: orderId);
    });
