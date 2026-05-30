import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/sign_up_usecase.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  final SignUpUsecase signUpUsecase;

  RegisterCubit(this.signUpUsecase) : super(const RegisterInitial());

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    emit(const RegisterLoading());
    try {
      await signUpUsecase(
        email: email,
        password: password,
        displayName: displayName,
      );
      emit(RegisterSuccess(email));
    } catch (e) {
      emit(RegisterFailure(_friendlyError(e)));
    }
  }

  void reset() => emit(const RegisterInitial());

  String _friendlyError(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('already registered') || msg.contains('already exists')) {
      return 'Email này đã được đăng ký. Vui lòng đăng nhập hoặc dùng email khác.';
    }
    if (msg.contains('invalid email') || msg.contains('invalid_email')) {
      return 'Địa chỉ email không hợp lệ.';
    }
    if (msg.contains('weak_password') || msg.contains('password')) {
      return 'Mật khẩu quá yếu. Vui lòng dùng ít nhất 6 ký tự.';
    }
    if (msg.contains('network') || msg.contains('socketexception')) {
      return 'Không có kết nối mạng. Vui lòng thử lại.';
    }
    return 'Đăng ký thất bại. Vui lòng thử lại.';
  }
}
