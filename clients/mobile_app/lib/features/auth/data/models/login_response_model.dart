import '../../../auth/domain/entities/user_entity.dart';

class LoginResponseModel {
  final String id;
  final String email;
  final String token;
  final String? name;

  LoginResponseModel({
    required this.id,
    required this.email,
    required this.token,
    this.name,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      token: json['token'] as String? ?? '',
      name: json['name'] as String?,
    );
  }

  UserEntity toEntity() => UserEntity(
    id: id,
    email: email,
    token: token,
    name: name,
  );
}
