import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../config/api_config.dart';
import 'auth_service.dart';

class ProductService {
  // Get all products
  static Future<List<Product>> getAllProducts({String? category}) async {
    try {
      String url = ApiConfig.products;
      if (category != null && category.isNotEmpty) {
        url += '?category=$category';
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['success']) {
          final List productsData = data['data'];
          return productsData.map((json) => Product.fromJson(json)).toList();
        }
      }
      
      return [];
    } catch (e) {
      print('Get products error: $e');
      return [];
    }
  }

  // Get product by ID
  static Future<Product?> getProductById(int id) async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.productById(id)),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['success']) {
          return Product.fromJson(data['data']);
        }
      }
      
      return null;
    } catch (e) {
      print('Get product error: $e');
      return null;
    }
  }

  // Create new product (Admin only)
  static Future<bool> createProduct(Product product) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.products),
        headers: AuthService.getAuthHeaders(),
        body: jsonEncode({
          'name': product.name,
          'category': product.category,
          'price': product.price,
          'stock': product.stock,
          'description': product.description,
          'image_url': product.imageUrl,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      
      return false;
    } catch (e) {
      print('Create product error: $e');
      return false;
    }
  }

  // Update product (Admin only)
  static Future<bool> updateProduct(Product product) async {
    try {
      final response = await http.put(
        Uri.parse(ApiConfig.productById(int.parse(product.id))),
        headers: AuthService.getAuthHeaders(),
        body: jsonEncode({
          'name': product.name,
          'category': product.category,
          'price': product.price,
          'stock': product.stock,
          'description': product.description,
          'image_url': product.imageUrl,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      
      return false;
    } catch (e) {
      print('Update product error: $e');
      return false;
    }
  }

  // Delete product (Admin only)
  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    try {
      final response = await http.delete(
        Uri.parse(ApiConfig.productById(id)),
        headers: AuthService.getAuthHeaders(),
      );

      final data = jsonDecode(response.body);
      
      return {
        'success': data['success'] == true,
        'message': data['message'] ?? 'Terjadi kesalahan',
      };
    } catch (e) {
      print('Delete product error: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan saat menghapus produk',
      };
    }
  }
}
