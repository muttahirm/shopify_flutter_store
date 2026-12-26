import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class RestoreSession {
  final AuthRepository _repository;

  const RestoreSession(this._repository);

  Future<AuthSession?> call() => _repository.restoreSession();
}
