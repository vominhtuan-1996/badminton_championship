import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpUsecase {
  final AuthRepository repository;
  VerifyOtpUsecase(this.repository);

  Future<UserEntity> call({
    required String email,
    required String token,
  }) =>
      repository.verifyOtp(email: email, token: token);

  Future<void> resend({required String email}) =>
      repository.resendOtp(email: email);
}
