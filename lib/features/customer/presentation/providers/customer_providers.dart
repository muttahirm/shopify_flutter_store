import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/customer_account_remote_data_source.dart';
import '../../data/repositories/customer_repository_impl.dart';
import '../../domain/entities/customer_profile.dart';
import '../../domain/repositories/customer_repository.dart';
import '../../domain/usecases/get_customer_profile.dart';

final customerDioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  ref.onDispose(() => dio.close());
  return dio;
});

final customerRemoteDataSourceProvider =
    Provider<CustomerAccountRemoteDataSource>((ref) {
      return CustomerAccountRemoteDataSource(ref.watch(customerDioProvider));
    });

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepositoryImpl(ref.watch(customerRemoteDataSourceProvider));
});

final getCustomerProfileProvider = Provider<GetCustomerProfile>((ref) {
  return GetCustomerProfile(ref.watch(customerRepositoryProvider));
});

final customerProfileProvider = FutureProvider.autoDispose<CustomerProfile?>((
  ref,
) async {
  final auth = ref.watch(authControllerProvider);
  final restoreSession = ref.watch(restoreSessionProvider);
  final getProfile = ref.watch(getCustomerProfileProvider);

  if (auth.isLoading) return null;
  if (auth.hasError) {
    Error.throwWithStackTrace(
      auth.error!,
      auth.stackTrace ?? StackTrace.current,
    );
  }
  if (auth.asData?.value == null) return null;

  final session = await restoreSession();
  if (session == null) return null;

  return getProfile(accessToken: session.accessToken);
});
