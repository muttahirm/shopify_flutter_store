import '../entities/customer_order.dart';
import '../repositories/customer_repository.dart';

class GetCustomerOrders {
  final CustomerRepository _repository;

  const GetCustomerOrders(this._repository);

  Future<CustomerOrdersPage> call({
    required String accessToken,
    String? after,
    int first = 20,
  }) {
    return _repository.getOrders(
      accessToken: accessToken,
      after: after,
      first: first,
    );
  }
}
