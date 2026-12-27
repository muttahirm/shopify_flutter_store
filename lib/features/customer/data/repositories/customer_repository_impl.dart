import '../../domain/entities/customer_profile.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_account_remote_data_source.dart';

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
}
