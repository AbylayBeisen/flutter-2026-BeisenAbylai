class AuthSession {
  final String token;
  final String userName;
  final String role;

  const AuthSession({
    required this.token,
    required this.userName,
    required this.role,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final token = json['token'] ?? json['accessToken'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('Missing token');
    }
    final firstName = json['firstName'] as String? ?? '';
    final lastName = json['lastName'] as String? ?? '';
    final fallbackName = json['username'] as String? ?? json['userName'] as String? ?? 'Student';
    final fullName = '$firstName $lastName'.trim();
    return AuthSession(
      token: token,
      userName: fullName.isNotEmpty ? fullName : fallbackName,
      role: json['role'] as String? ?? 'student',
    );
  }
}