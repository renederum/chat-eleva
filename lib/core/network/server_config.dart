class ServerConfig {
  ServerConfig._();

  static const String baseUrl = String.fromEnvironment(
    'SERVER_URL',
    defaultValue: 'http://localhost:5280',
  );
}
