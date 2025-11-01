import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/order.dart';
import '../../services/firestore_service.dart';
import 'order_status_screen.dart';

class PaymentQRScreen extends StatelessWidget {
  final Order order;
  final FirestoreService _firestoreService = FirestoreService();

  PaymentQRScreen({Key? key, required this.order}) : super(key: key);

  Future<void> _handlePaymentComplete(BuildContext context) async {
    try {
      await _firestoreService.updateOrderStatus(order.id!, 'Paid');
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const OrderStatusScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Có lỗi xảy ra khi cập nhật trạng thái đơn hàng'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán QR'),
        centerTitle: true,
        backgroundColor: Colors.pink,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Quét mã QR để thanh toán',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
              child: Image.asset(
                'assets/images/payment/vietqr.png',
                height: 220,
                width: 220,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Text('Không tải được ảnh QR'),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'NGUYỄN ĐẶNG HƯNG',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const Text(
              'CAKE Bank - 0782717662',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Text(
              'Tổng tiền: ${order.totalAmount.toStringAsFixed(0)}đ',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 18, color: Colors.pink),
            ),
            const SizedBox(height: 10),
            const Text(
              'Vui lòng quét mã QR bằng ứng dụng ngân hàng hoặc ví điện tử để chuyển khoản.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(
                          text: 'Thanh toan don hang ${order.id}'),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đã sao chép nội dung chuyển khoản'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                ),
                const Text('Sao chép nội dung chuyển khoản'),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _handlePaymentComplete(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  child: const Text('Đã thanh toán xong'),
                ),
                ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text('Lý do hủy thanh toán'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: const Icon(Icons.payment),
                                title: const Text('Thay đổi cách thanh toán'),
                                onTap: () => Navigator.of(context)
                                  ..pop()
                                  ..pop(),
                              ),
                              ListTile(
                                leading: const Icon(Icons.location_on),
                                title: const Text('Thay đổi địa chỉ'),
                                onTap: () => Navigator.of(context)
                                  ..pop()
                                  ..pop(),
                              ),
                              ListTile(
                                leading: const Icon(Icons.shopping_cart),
                                title: const Text('Mua sản phẩm khác'),
                                onTap: () {
                                  Navigator.of(context)
                                    ..pop()
                                    ..pop();
                                  Navigator.of(context)
                                      .popUntil((route) => route.isFirst);
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.help_outline),
                                title: const Text('Vấn đề khác'),
                                onTap: () {
                                  Navigator.of(context)
                                    ..pop()
                                    ..pop();
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const OrderStatusScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Quay lại'),
                            ),
                          ],
                        );
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  child: const Text('Hủy thanh toán'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
