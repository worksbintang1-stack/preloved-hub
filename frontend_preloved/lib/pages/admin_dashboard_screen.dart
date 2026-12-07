import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../utils/colors.dart';
import '../services/product_service.dart';
import '../services/order_service.dart';
import 'admin_products_screen.dart';
import 'admin_orders_screen.dart';

// Halaman dashboard admin dengan professional design
class AdminDashboardScreen extends StatefulWidget {
  final User user;

  const AdminDashboardScreen({required this.user});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isLoading = true;
  List<Product> _products = [];
  List<Order> _orders = [];
  
  int get totalProducts => _products.length;
  int get totalOrders => _orders.length;
  int get pendingOrders => _orders.where((o) => o.status == 'pending').length;
  int get completedOrders => _orders.where((o) => o.status == 'completed').length;
  double get totalRevenue => _orders
      .where((o) => o.status == 'completed')
      .fold(0.0, (sum, order) => sum + order.totalPrice);
  List<Product> get lowStockProducts => _products.where((p) => p.stock <= 5).toList();

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    final products = await ProductService.getAllProducts();
    final orders = await OrderService.getAllOrders();

    setState(() {
      _products = products;
      _orders = orders;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 768;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: AppColors.primary))
            : RefreshIndicator(
                onRefresh: _loadDashboardData,
                color: AppColors.primary,
                child: SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      // Modern Header with Gradient
                      _buildHeader(),
                      
                      // Dashboard Content
                      Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Statistics Cards
                            _buildStatisticsSection(isDesktop),
                            SizedBox(height: AppSpacing.lg),
                            
                            // Quick Actions
                            _buildQuickActions(),
                            SizedBox(height: AppSpacing.lg),
                            
                            // Low Stock Alert
                            if (lowStockProducts.isNotEmpty) ...[
                              _buildLowStockSection(),
                              SizedBox(height: AppSpacing.lg),
                            ],
                            
                            // Recent Orders
                            _buildRecentOrdersSection(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        boxShadow: [AppShadows.md],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      Icons.dashboard_outlined,
                      color: AppColors.textOnPrimary,
                      size: 28,
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dashboard Admin',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                      Text(
                        'Halo, ${widget.user.name}!',
                        style: AppTypography.body.copyWith(
                          color: AppColors.textOnPrimary.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.admin_panel_settings,
                  color: AppColors.textOnPrimary,
                  size: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ringkasan Statistik', style: AppTypography.h3),
        SizedBox(height: AppSpacing.md),
        
        // Grid of stat cards
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.5,
          children: [
            _buildModernStatCard(
              icon: Icons.inventory_2_outlined,
              label: 'Total Produk',
              value: totalProducts.toString(),
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
              ),
              trend: '+12%',
            ),
            _buildModernStatCard(
              icon: Icons.shopping_cart_outlined,
              label: 'Total Pesanan',
              value: totalOrders.toString(),
              gradient: LinearGradient(
                colors: [AppColors.accent, AppColors.accentLight],
              ),
              trend: '+8%',
            ),
            _buildModernStatCard(
              icon: Icons.pending_actions,
              label: 'Menunggu',
              value: pendingOrders.toString(),
              gradient: LinearGradient(
                colors: [AppColors.warning, Color(0xFFFBBF24)],
              ),
            ),
            _buildModernStatCard(
              icon: Icons.check_circle_outline,
              label: 'Selesai',
              value: completedOrders.toString(),
              gradient: LinearGradient(
                colors: [AppColors.success, Color(0xFF34D399)],
              ),
            ),
          ],
        ),
        
        SizedBox(height: AppSpacing.md),
        
        // Revenue Card (Full Width)
        _buildRevenueCard(),
      ],
    );
  }

  Widget _buildModernStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Gradient gradient,
    String? trend,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [AppShadows.md],
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                if (trend != null)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      trend,
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTypography.h2.copyWith(
                    color: Colors.white,
                    fontSize: 28,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueCard() {
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.secondary, AppColors.secondaryLight],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [AppShadows.lg],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.attach_money,
                      color: Colors.white,
                      size: 28,
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Text(
                      'Total Revenue',
                      style: AppTypography.h4.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  'Rp ${_formatPrice(totalRevenue)}',
                  style: AppTypography.h2.copyWith(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Dari pesanan selesai',
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.trending_up,
              color: Colors.white,
              size: 36,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: AppTypography.h3),
        SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.add_box_outlined,
                label: 'Tambah Produk',
                color: AppColors.primary,
                onTap: () {
                  // Navigate to add product
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminProductsScreen(user: widget.user),
                    ),
                  );
                },
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: _buildActionCard(
                icon: Icons.list_alt,
                label: 'Lihat Pesanan',
                color: AppColors.accent,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminOrdersScreen(user: widget.user),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
          boxShadow: [AppShadows.sm],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: AppTypography.labelLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLowStockSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Stok Rendah', style: AppTypography.h3),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                '${lowStockProducts.length} Produk',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        ...lowStockProducts.take(5).map((product) => _buildLowStockCard(product)),
        if (lowStockProducts.length > 5)
          Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm),
            child: Center(
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminProductsScreen(user: widget.user),
                    ),
                  );
                },
                child: Text(
                  'Lihat Semua',
                  style: AppTypography.labelLarge.copyWith(color: AppColors.accent),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRecentOrdersSection() {
    final recentOrders = _orders.take(5).toList();
    
    if (recentOrders.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Pesanan Terbaru', style: AppTypography.h3),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminOrdersScreen(user: widget.user),
                  ),
                );
              },
              child: Text(
                'Lihat Semua',
                style: AppTypography.labelLarge.copyWith(color: AppColors.accent),
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        ...recentOrders.map((order) => _buildRecentOrderCard(order)),
      ],
    );
  }

  Widget _buildRecentOrderCard(Order order) {
    Color statusColor;
    String statusText;
    
    switch (order.status) {
      case 'pending':
        statusColor = AppColors.warning;
        statusText = 'Menunggu';
        break;
      case 'completed':
        statusColor = AppColors.success;
        statusText = 'Selesai';
        break;
      case 'cancelled':
        statusColor = AppColors.error;
        statusText = 'Dibatalkan';
        break;
      default:
        statusColor = AppColors.textLight;
        statusText = order.status;
    }

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppShadows.sm],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              Icons.receipt_long,
              color: statusColor,
              size: 24,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${order.id}',
                  style: AppTypography.labelLarge,
                ),
                Text(
                  'Rp ${_formatPrice(order.totalPrice)}',
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              statusText,
              style: AppTypography.bodySmall.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLowStockCard(Product product) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
        boxShadow: [AppShadows.sm],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.error.withOpacity(0.1), AppColors.error.withOpacity(0.2)],
              ),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              _getCategoryIcon(product.category),
              color: AppColors.error,
              size: 24,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: AppTypography.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  product.category,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              'Stok: ${product.stock}',
              style: AppTypography.bodySmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    if (category == 'Baju') return Icons.checkroom;
    if (category == 'Sepatu') return Icons.shopping_bag;
    if (category == 'Kamera') return Icons.camera_alt;
    return Icons.category;
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}
