import 'dart:convert';
import 'dart:math';

/// Сесія користувача: випадковий токен + пошта власника.
///
/// Токен генерується криптографічно стійким [Random.secure] і з
/// реальним бекендом замінився б на токен, виданий сервером.
class Session {
  const Session({
    required this.token,
    required this.email,
    required this.createdAt,
  });

  factory Session.create(String email, {DateTime? now}) {
    final random = Random.secure();
    final bytes = [for (var i = 0; i < 32; i++) random.nextInt(256)];
    return Session(
      token: base64Url.encode(bytes),
      email: email,
      createdAt: now ?? DateTime.now(),
    );
  }

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      token: json['token'] as String,
      email: json['email'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  /// Після цього строку потрібно увійти знову.
  static const Duration lifetime = Duration(days: 30);

  final String token;
  final String email;
  final DateTime createdAt;

  bool isExpired({DateTime? now}) {
    return (now ?? DateTime.now()).isAfter(createdAt.add(lifetime));
  }

  Map<String, dynamic> toJson() => {
    'token': token,
    'email': email,
    'createdAt': createdAt.toIso8601String(),
  };
}
