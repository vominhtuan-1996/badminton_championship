import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login({
    required String email,
    required String password,
  });

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  });

  Future<UserEntity> verifyOtp({
    required String email,
    required String token,
  });

  Future<void> resendOtp({required String email});

  Future<UserEntity> signInWithGoogle();
  Future<UserEntity> signInWithApple();

  Future<void> logout();
  Future<UserEntity?> getCurrentUser();
}
