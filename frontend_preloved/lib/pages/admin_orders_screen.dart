import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/order.dart';
import '../utils/colors.dart';
import '../utils/dummy_data.dart';
import '../widgets/order_card.dart';

// Halaman kelola pesanan admin
class AdminOrdersScreen extends StatefulWidget {
  final User user;

  const AdminOrdersScreen({required this.user});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _selectedFilter = 'Semua';
  final List<String> _filters = ['Semua', 'Menunggu', 'Diproses', 'Selesai', 'Dibatalkan'];

  List<Order> get _filteredOrders {
    var orders = dummyOrders;

    if (_selectedFilter == 'Menunggu') {
      orders = orders.where((o) => o.status == 'pending').toList();
    } else if (_selectedFilter == 'Diproses') {
      orders = orders.where((o) => o.status == 'processing').toList();
    } else if (_selectedFilter == 'Selesai') {
      orders = orders.where((o) => o.status == 'completed').toList();
    } else if (_selectedFilter == 'Dibatalkan') {
      orders = orders.where((o) => o.status == 'cancelled').toList();
    }

    // Urutkan dari yang terbaru
    orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return orders;
  }

  void _changeOrderStatus(Order order) {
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
                'Ubah Status Pesanan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: 16),
              _buildStatusOption(order, 'pending', 'Menunggu', AppColors.warning),
              _buildStatusOption(order, 'processing', 'Diproses', Colors.blue),
              _buildStatusOption(order, 'completed', 'Selesai', AppColors.success),
              _buildStatusOption(order, 'cancelled', 'Dibatalkan', AppColors.error),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusOption(Order order, String status, String label, Color color) {
    final isCurrentStatus = order.status == status;
    return ListTile(
      leading: Icon(
        isCurrentStatus ? Icons.check_circle : Icons.circle_outlined,
        color: color,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isCurrentStatus ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isCurrentStatus
          ? Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color),
              ),
              child: Text(
                'Saat ini',
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      onTap: () {
        if (!isCurrentStatus) {
          setState(() {
            final index = dummyOrders.indexWhere((o) => o.id == order.id);
            if (index != -1) {
              dummyOrders[index] = Order(
                id: order.id,
                productId: order.productId,
                productName: order.productName,
                productImage: order.productImage,
                price: order.price,
                quantity: order.quantity,
                customerName: order.customerName,
                customerAddress: order.customerAddress,
                customerPhone: order.customerPhone,
                orderDate: order.orderDate,
                status: status,
              );
            }
          });
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Status pesanan berhasil diubah'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    'Kelola Pesanan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textColor,
                    ),
                  ),
                ],
              ),
            ),
            // Filter status
            Container(
              height: 50,
              padding: EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filters.length,
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          filter,
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Daftar pesanan
            Expanded(
              child: _filteredOrders.isEmpty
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
                      itemCount: _filteredOrders.length,
                      itemBuilder: (context, index) {
                        final order = _filteredOrders[index];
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

  void _showOrderDetail(BuildContext context, Order order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              padding: EdgeInsets.all(24),
              child: ListView(
                controller: scrollController,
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
                  SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _changeOrderStatus(order);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Ubah Status Pesanan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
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
