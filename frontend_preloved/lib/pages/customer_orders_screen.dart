import 'package:flutter/material.dart';
import '../models/user.dart';
import '../utils/colors.dart';
import '../utils/dummy_data.dart';
import '../widgets/order_card.dart';

// Halaman riwayat pesanan customer
class CustomerOrdersScreen extends StatefulWidget {
  final User user;

  const CustomerOrdersScreen({required this.user});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  @override
  Widget build(BuildContext context) {
    // Filter pesanan berdasarkan user
    final userOrders = dummyOrders
        .where((order) => order.customerName == widget.user.name)
        .toList();

    // Urutkan dari yang terbaru
    userOrders.sort((a, b) => b.orderDate.compareTo(a.orderDate));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(16),
              color: AppColors.cardColor,
              child: Row(
                children: [
                  Icon(Icons.receipt_long, color: AppColors.primary, size: 28),
                  SizedBox(width: 12),
                  Text(
                    'Riwayat Pesanan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textColor,
                    ),
                  ),
                ],
              ),
            ),
            // Daftar pesanan
            Expanded(
              child: userOrders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Belum ada pesanan',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: userOrders.length,
                      itemBuilder: (context, index) {
                        final order = userOrders[index];
                        return OrderCard(
                          order: order,
                          onTap: () {
                            _showOrderDetail(context, order);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrderDetail(BuildContext context, order) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Detail Pesanan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: 16),
              _buildDetailRow('ID Pesanan', order.id),
              _buildDetailRow('Produk', order.productName),
              _buildDetailRow('Jumlah', '${order.quantity} item'),
              _buildDetailRow('Harga Satuan', 'Rp ${_formatPrice(order.price)}'),
              _buildDetailRow(
                  'Total', 'Rp ${_formatPrice(order.totalPrice)}', bold: true),
              Divider(height: 24),
              _buildDetailRow('Nama', order.customerName),
              _buildDetailRow('Telepon', order.customerPhone),
              _buildDetailRow('Alamat', order.customerAddress),
              SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textColor,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}
