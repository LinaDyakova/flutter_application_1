class DevelopmentConfig {
  // Для локальной разработки в VS Code
  static const String baseUrl = 'http://localhost:5186';
  static const String apiBaseUrl = '$baseUrl/api';
  
  // Endpoints
  static const String carsEndpoint = '$apiBaseUrl/cars';
  static const String buyersEndpoint = '$apiBaseUrl/buyers';
  static const String salesEndpoint = '$apiBaseUrl/sales';
  
  // Headers с улучшенной поддержкой CORS
  static final Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}