import '../repositories/auth_repository.dart';

class SignUpUsecase {
  final AuthRepository repository;

  SignUpUsecase(this.repository);

  Future<void> call({
    required String email,
    required String password,
    required String displayName,
  }) async {
    return repository.signUp(
      email: email,
      password: password,
      displayName: displayName,
    );
  }
}
