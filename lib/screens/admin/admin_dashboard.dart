import 'package:flutter/material.dart';
import 'package:di_dong_trang_suc/services/auth_service.dart';
import 'package:di_dong_trang_suc/screens/admin/product_list_screen.dart'; 
import 'package:di_dong_trang_suc/screens/admin/analytics_screen.dart';
import 'package:di_dong_trang_suc/screens/admin/voucher_admin_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Theme.of(context).primaryColor, // Dùng màu Rose Gold
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await AuthService().signOut();
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: <Widget>[
              // 1. Quản lý Sản phẩm
              _buildAdminCard(context, 'Quản lý Sản phẩm', Icons.diamond, Colors.blue, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProductListScreen()),
                );
              }),
              
              // 2. Quản lý Đơn hàng
              _buildAdminCard(context, 'Quản lý Đơn hàng', Icons.receipt_long, Colors.green, () {
                 Navigator.pushNamed(context, '/admin/orders');
              }),
              
              // 3. Thống kê & Báo cáo
              _buildAdminCard(context, 'Thống kê & Báo cáo', Icons.analytics, Colors.orange, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
                );
              }),
              
              // 4. Quản lý Người dùng
              _buildAdminCard(context, 'Quản lý Người dùng', Icons.people, Colors.purple, () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chức năng Quản lý Người dùng chưa triển khai.')));
              }),

              // 5. Quản lý mã giảm giá
              _buildAdminCard(context, 'Quản lý mã giảm giá', Icons.card_giftcard, Colors.red, () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const VoucherAdminScreen()),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
  // final accentColor = Theme.of(context).primaryColor;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 130,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.12), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.13),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: color.withOpacity(0.18), width: 1.2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: color.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(16),
                child: Icon(icon, size: 36, color: color),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade900,
                    letterSpacing: 0.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 20, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}