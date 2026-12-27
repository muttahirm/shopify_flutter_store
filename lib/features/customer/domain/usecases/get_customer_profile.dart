import '../entities/customer_profile.dart';
import '../repositories/customer_repository.dart';

class GetCustomerProfile {
  final CustomerRepository _repository;

  const GetCustomerProfile(this._repository);

  Future<CustomerProfile> call({required String accessToken}) {
    return _repository.getCustomerProfile(accessToken: accessToken);
  }
}
