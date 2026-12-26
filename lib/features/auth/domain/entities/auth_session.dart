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

  bool get isExpired {
    final expiry = expiresAt;

    if (expiry == null) return true;

    // Allow a small buffer before actual expiry.
    return !expiry.toUtc().isAfter(
      DateTime.now().toUtc().add(const Duration(seconds: 60)),
    );
  }
}
