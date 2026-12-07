import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }
  
  // Auth endpoints
  static String get login => '$baseUrl/auth/login';
  static String get register => '$baseUrl/auth/register';
  static String get me => '$baseUrl/auth/me';
  
  // Product endpoints
  static String get products => '$baseUrl/products';
  static String productById(int id) => '$baseUrl/products/$id';
  
  // Order endpoints
  static String get orders => '$baseUrl/orders';
  static String orderById(int id) => '$baseUrl/orders/$id';
  static String orderStatus(int id) => '$baseUrl/orders/$id/status';
  static String orderCancel(int id) => '$baseUrl/orders/$id/cancel';
  
  // User endpoints
  static String get profile => '$baseUrl/users/profile';
}
