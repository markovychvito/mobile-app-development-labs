import 'package:my_project/domain/models/user.dart';

/// DTO користувача: точно повторює JSON сервера
/// `{"name": "...", "email": "...", "createdAt": "ISO-8601"}`.
class UserDto {
  const UserDto({
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) => UserDto(
    name: json['name'] as String,
    email: json['email'] as String,
    createdAt: json['createdAt'] as String,
  );

  factory UserDto.fromDomain(User user) => UserDto(
    name: user.name,
    email: user.email,
    createdAt: user.createdAt.toUtc().toIso8601String(),
  );

  final String name;
  final String email;
  final String createdAt;

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'createdAt': createdAt,
  };

  User toDomain() => User(
    name: name,
    email: email,
    createdAt: DateTime.parse(createdAt).toLocal(),
  );
}

/// Відповідь `/auth/login` і `/auth/register`: `{"token", "user"}`.
class AuthResponseDto {
  const AuthResponseDto({required this.token, required this.user});

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    return AuthResponseDto(
      token: json['token'] as String,
      user: UserDto.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  final String token;
  final UserDto user;
}
