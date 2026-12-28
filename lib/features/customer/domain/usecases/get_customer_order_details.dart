import '../entities/customer_order_details.dart';
import '../repositories/customer_repository.dart';

class GetCustomerOrderDetails {
  final CustomerRepository _repository;

  const GetCustomerOrderDetails(this._repository);

  Future<CustomerOrderDetails?> call({
    required String accessToken,
    required String orderId,
  }) {
    return _repository.getOrderDetails(
      accessToken: accessToken,
      orderId: orderId,
    );
  }
}
