class AuthResponse {
  final int userId;
  String fullName;
  final String email;
  final String role;
  final String accessToken;
  final String tokenType;
  final String message;

  AuthResponse({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
    required this.accessToken,
    required this.tokenType,
    required this.message,
  });

  bool get isAdmin => role == 'ADMIN';

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      userId: json['userId'],
      fullName: json['fullName'],
      email: json['email'],
      role: json['role'] ?? 'USER',
      accessToken: json['accessToken'],
      tokenType: json['tokenType'],
      message: json['message'],
    );
  }
}
