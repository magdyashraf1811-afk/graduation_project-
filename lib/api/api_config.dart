class ApiConfig {
  static const String baseUrl = 'https://dodge-bouncy-dominion.ngrok-free.dev';

  static Map<String, String> headers({String? token}) => {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true', // مهم مع ngrok
    if (token != null) 'Authorization': 'Bearer $token',
  };
}