class AppConfig {
  const AppConfig._();

  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static const String googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
  );

  static String? get googleServerClientIdOrNull =>
      googleServerClientId.trim().isEmpty ? null : googleServerClientId.trim();

  static String? get googleClientIdOrNull =>
      googleClientId.trim().isEmpty ? null : googleClientId.trim();
}
