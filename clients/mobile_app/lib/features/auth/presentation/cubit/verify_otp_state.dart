import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

abstract class VerifyOtpState extends Equatable {
  const VerifyOtpState();
  @override
  List<Object?> get props => [];
}

class VerifyOtpInitial extends VerifyOtpState {
  const VerifyOtpInitial();
}

class VerifyOtpLoading extends VerifyOtpState {
  const VerifyOtpLoading();
}

class VerifyOtpSuccess extends VerifyOtpState {
  final UserEntity user;
  const VerifyOtpSuccess(this.user);
  @override
  List<Object?> get props => [user];
}

class VerifyOtpFailure extends VerifyOtpState {
  final String message;
  const VerifyOtpFailure(this.message);
  @override
  List<Object?> get props => [message];
}

class ResendOtpLoading extends VerifyOtpState {
  const ResendOtpLoading();
}

class ResendOtpSuccess extends VerifyOtpState {
  const ResendOtpSuccess();
}
