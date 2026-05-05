class ApiConfig {
  static const String baseUrl = 'https://fixirec.com/fixiapp/api';
  static const String storageUrl = 'https://fixirec.com/fixiapp/storage';
  static const int connectTimeout = 10000;
  static const int receiveTimeout = 3000;
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
