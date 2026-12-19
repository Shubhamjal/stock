class ApiConfig {
  // Connection timeout
  static const Duration connectionTimeout =
  Duration(seconds: 15);

  // Response timeout
  static const Duration receiveTimeout =
  Duration(seconds: 20);

  // Default headers
  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}