class AuthSession {
  final String accessToken;
  final String? refreshToken;
  final String? idToken;
  final DateTime? expiresAt;

  const AuthSession({
    required this.accessToken,
    this.refreshToken,
    this.idToken,
    this.expiresAt,
  });
}
