import '../entities/cart_mutation_result.dart';
import '../repositories/cart_repository.dart';

class UpdateCartBuyerIdentity {
  final CartRepository _repository;

  const UpdateCartBuyerIdentity(this._repository);

  Future<CartMutationResult> call({
    required String cartId,
    required String? customerAccessToken,
  }) {
    return _repository.updateBuyerIdentity(
      cartId: cartId,
      customerAccessToken: customerAccessToken,
    );
  }
}
