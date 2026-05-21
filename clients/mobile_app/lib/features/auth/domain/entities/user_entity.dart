import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String token;
  final String? refreshToken;
  final String? name;
  final String? avatarUrl;
  final String? provider;

  const UserEntity({
    required this.id,
    required this.email,
    required this.token,
    this.refreshToken,
    this.name,
    this.avatarUrl,
    this.provider,
  });

  @override
  List<Object?> get props => [id, email, token, refreshToken, name, avatarUrl, provider];
}
