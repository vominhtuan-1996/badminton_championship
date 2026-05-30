import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUsecase {
  final AuthRepository repository;

  LoginUsecase(this.repository);

  Future<UserEntity> call({
    required String email,
    required String password,
  }) async {
    return await repository.login(email: email, password: password);
  }

  Future<UserEntity> signInWithGoogle() async {
    return await repository.signInWithGoogle();
  }

  Future<UserEntity> signInWithApple() async {
    return await repository.signInWithApple();
  }
}
