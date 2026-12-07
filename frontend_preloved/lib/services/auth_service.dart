import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../config/api_config.dart';

class AuthService {
  static String? _token;
  static User? _currentUser;

  // Get token
  static String? get token => _token;
  
  // Get current user
  static User? get currentUser => _currentUser;

  // Register dengan API backend
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'role': role,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': data['success'] ?? true,
          'message': data['message'] ?? 'Registrasi berhasil',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Registrasi gagal',
        };
      }
    } catch (e) {
      print('Register error: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan koneksi',
      };
    }
  }

  // Login dengan API backend
  static Future<User?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['success']) {
          _token = data['data']['token'];
          
          final userData = data['data']['user'];
          _currentUser = User(
            id: userData['id'].toString(),
            name: userData['name'],
            email: userData['email'],
            role: userData['role'],
          );
          
          return _currentUser;
        }
      }
      
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  // Logout
  static void logout() {
    _token = null;
    _currentUser = null;
  }

  // Check apakah user adalah admin
  static bool isAdmin(User user) {
    return user.role == 'admin';
  }

  // Check apakah user adalah customer
  static bool isCustomer(User user) {
    return user.role == 'customer';
  }
  
  // Get authorization headers
  static Map<String, String> getAuthHeaders() {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_token',
    };
  }
}
