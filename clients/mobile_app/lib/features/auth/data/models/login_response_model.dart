import '../../../auth/domain/entities/user_entity.dart';

class LoginResponseModel {
  final String id;
  final String email;
  final String token;
  final String? refreshToken;
  final String? name;
  final String? avatarUrl;
  final String? provider;

  LoginResponseModel({
    required this.id,
    required this.email,
    required this.token,
    this.refreshToken,
    this.name,
    this.avatarUrl,
    this.provider,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    // Handle backend response format
    final user = json['user'] as Map<String, dynamic>? ?? {};
    final userMetadata = user['user_metadata'] as Map<String, dynamic>? ?? {};

    return LoginResponseModel(
      id: user['id'] as String? ?? json['id'] as String? ?? '',
      email: user['email'] as String? ?? json['email'] as String? ?? '',
      token: json['access_token'] as String? ?? json['token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String?,
      name: userMetadata['full_name'] as String? ?? json['name'] as String?,
      avatarUrl: userMetadata['avatar_url'] as String? ?? json['avatar_url'] as String?,
      provider: json['provider'] as String?,
    );
  }

  UserEntity toEntity() => UserEntity(
    id: id,
    email: email,
    token: token,
    refreshToken: refreshToken,
    name: name,
    avatarUrl: avatarUrl,
    provider: provider,
  );
}
