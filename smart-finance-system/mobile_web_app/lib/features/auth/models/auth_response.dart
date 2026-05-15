class AuthResponse {
  final int userId;
  final String fullName;
  final String email;
  final String accessToken;
  final String tokenType;
  final String message;

  AuthResponse({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.accessToken,
    required this.tokenType,
    required this.message,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      userId: json['userId'],
      fullName: json['fullName'],
      email: json['email'],
      accessToken: json['accessToken'],
      tokenType: json['tokenType'],
      message: json['message'],
    );
  }
}
