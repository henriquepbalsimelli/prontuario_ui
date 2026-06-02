class StoredSession {
  const StoredSession({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    required this.email,
    required this.doctorId,
  });

  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final String email;
  final String? doctorId;
}
