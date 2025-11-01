import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:di_dong_trang_suc/models/order.dart';
import 'package:di_dong_trang_suc/services/firestore_service.dart';

class OrderStatusScreen extends StatelessWidget {
  const OrderStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Lấy stream các đơn hàng từ FirestoreService
    final orderStream = Provider.of<FirestoreService>(context).getCurrentUserOrders();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tình trạng đơn hàng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        backgroundColor: Colors.pink,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Order>>(
        stream: orderStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Bạn chưa có đơn hàng nào.'));
          }

          final orders = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              Color statusColor;
              IconData statusIcon;
              switch (order.status) {
                case 'Pending':
                  statusColor = Colors.orange;
                  statusIcon = Icons.hourglass_empty;
                  break;
                case 'Confirmed':
                  statusColor = Colors.blue;
                  statusIcon = Icons.check_circle_outline;
                  break;
                case 'Shipping':
                  statusColor = Colors.purple;
                  statusIcon = Icons.local_shipping;
                  break;
                case 'Delivered':
                  statusColor = Colors.green;
                  statusIcon = Icons.check_circle;
                  break;
                case 'Canceled':
                  statusColor = Colors.red;
                  statusIcon = Icons.cancel;
                  break;
                default:
                  statusColor = Colors.grey;
                  statusIcon = Icons.help_outline;
              }
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                shadowColor: statusColor.withOpacity(0.10),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withOpacity(0.13),
                    radius: 28,
                    child: Icon(statusIcon, color: statusColor, size: 32),
                  ),
                  title: Text(
                    'Đơn hàng #${order.id!.substring(0, 8)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text(
                        'Tổng tiền: ${order.totalAmount.toStringAsFixed(0)} VNĐ',
                        style: const TextStyle(fontSize: 15, color: Colors.black87, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.info_outline, size: 17, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            order.status,
                            style: TextStyle(fontWeight: FontWeight.w700, color: statusColor, fontSize: 15),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        order.orderDate.toString().split(' ')[0],
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      const SizedBox(height: 6),
                      const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
                    ],
                  ),
                  onTap: () {
                    // TODO: Chuyển đến OrderDetailScreen nếu cần
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}