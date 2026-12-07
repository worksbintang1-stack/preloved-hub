import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/order.dart';

class OrderService {
  // Get all orders (admin)
  static Future<List<Order>> getAllOrders() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/orders'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Order.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  // Get orders by user ID (customer)
  static Future<List<Order>> getOrdersByUserId(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/orders/user/$userId'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Order.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching user orders: $e');
      return [];
    }
  }

  // Create new order
  static Future<Map<String, dynamic>> createOrder({
    required int userId,
    required int productId,
    required int quantity,
    required double totalPrice,
    required String customerName,
    required String customerPhone,
    required String shippingAddress,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/orders'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userId': userId,
          'productId': productId,
          'quantity': quantity,
          'totalPrice': totalPrice,
          'customerName': customerName,
          'customerPhone': customerPhone,
          'shippingAddress': shippingAddress,
        }),
      );

      if (response.statusCode == 201) {
        return {'success': true, 'message': 'Order berhasil dibuat'};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'message': error['message'] ?? 'Gagal membuat order'};
      }
    } catch (e) {
      print('Error creating order: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Update order status (admin)
  static Future<Map<String, dynamic>> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/orders/$orderId/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': status}),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Status order berhasil diupdate'};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'message': error['message'] ?? 'Gagal update status'};
      }
    } catch (e) {
      print('Error updating order status: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Delete order (admin)
  static Future<Map<String, dynamic>> deleteOrder(int orderId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/orders/$orderId'),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Order berhasil dihapus'};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'message': error['message'] ?? 'Gagal menghapus order'};
      }
    } catch (e) {
      print('Error deleting order: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }
}
