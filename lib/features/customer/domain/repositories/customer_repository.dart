import '../entities/customer_profile.dart';

abstract interface class CustomerRepository {
  Future<CustomerProfile> getCustomerProfile({required String accessToken});
}
