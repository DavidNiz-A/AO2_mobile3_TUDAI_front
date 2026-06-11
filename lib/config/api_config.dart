class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5137',
  );

  static const String authPath = '/api/auth';
  static const String contactsPath = '/api/contactos';
}