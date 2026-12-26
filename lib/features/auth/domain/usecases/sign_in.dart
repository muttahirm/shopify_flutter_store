import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class SignIn {
  final AuthRepository _repository;

  const SignIn(this._repository);

  Future<AuthSession> call() => _repository.signIn();
}
