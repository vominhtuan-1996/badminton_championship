import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import 'verify_otp_state.dart';

class VerifyOtpCubit extends Cubit<VerifyOtpState> {
  final VerifyOtpUsecase verifyOtpUsecase;

  VerifyOtpCubit(this.verifyOtpUsecase) : super(const VerifyOtpInitial());

  Future<void> verify({required String email, required String token}) async {
    emit(const VerifyOtpLoading());
    try {
      final user = await verifyOtpUsecase(email: email, token: token);
      emit(VerifyOtpSuccess(user));
    } catch (e) {
      emit(VerifyOtpFailure(_friendlyError(e)));
    }
  }

  Future<void> resend({required String email}) async {
    emit(const ResendOtpLoading());
    try {
      await verifyOtpUsecase.resend(email: email);
      emit(const ResendOtpSuccess());
    } catch (e) {
      emit(VerifyOtpFailure('Không thể gửi lại OTP. Vui lòng thử lại.'));
    }
  }

  void reset() => emit(const VerifyOtpInitial());

  String _friendlyError(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('expired') || msg.contains('hết hạn')) {
      return 'Mã OTP đã hết hạn. Vui lòng yêu cầu mã mới.';
    }
    if (msg.contains('invalid') || msg.contains('incorrect') || msg.contains('wrong')) {
      return 'Mã OTP không đúng. Vui lòng kiểm tra lại.';
    }
    if (msg.contains('network') || msg.contains('socketexception')) {
      return 'Không có kết nối mạng. Vui lòng thử lại.';
    }
    return 'Xác thực thất bại. Vui lòng thử lại.';
  }
}
