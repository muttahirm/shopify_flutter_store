import '../entities/customer_order.dart';
import '../entities/customer_profile.dart';
import '../entities/customer_order_details.dart';

abstract interface class CustomerRepository {
  Future<CustomerProfile> getCustomerProfile({required String accessToken});

  Future<CustomerOrdersPage> getOrders({
    required String accessToken,
    String? after,
    int first = 20,
  });

  Future<CustomerOrderDetails?> getOrderDetails({
    required String accessToken,
    required String orderId,
  });
}
