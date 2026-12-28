import '../../domain/entities/customer_order_details.dart';
import '../../domain/entities/customer_profile.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_account_remote_data_source.dart';
import '../../domain/entities/customer_order.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerAccountRemoteDataSource _remote;

  const CustomerRepositoryImpl(this._remote);

  @override
  Future<CustomerProfile> getCustomerProfile({
    required String accessToken,
  }) async {
    final model = await _remote.getCustomerProfile(accessToken: accessToken);

    return model.toEntity();
  }

  @override
  Future<CustomerOrdersPage> getOrders({
    required String accessToken,
    String? after,
    int first = 20,
  }) async {
    final model = await _remote.getOrders(
      accessToken: accessToken,
      after: after,
      first: first,
    );

    return model.toEntity();
  }

  @override
  Future<CustomerOrderDetails?> getOrderDetails({
    required String accessToken,
    required String orderId,
  }) async {
    final model = await _remote.getOrderDetails(
      accessToken: accessToken,
      orderId: orderId,
    );

    return model?.toEntity();
  }
}
