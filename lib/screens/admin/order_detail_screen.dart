import 'package:flutter/material.dart';
import 'package:di_dong_trang_suc/services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  final Map<String, dynamic> orderData;

  const OrderDetailScreen({super.key, required this.orderId, required this.orderData});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late String _currentStatus;
  final List<String> _statusOptions = ['Pending', 'Confirmed', 'Shipped', 'Delivered', 'Canceled'];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.orderData['status'] ?? 'Pending';
  }

  void _updateStatus() async {
    setState(() {
      _isSaving = true;
    });
    
    try {
      await FirestoreService().updateOrderStatus(widget.orderId, _currentStatus);
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật trạng thái đơn hàng thành công!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi cập nhật: $e')),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.orderData;
    final items = List<Map<String, dynamic>>.from(data['items'] ?? []);
    final orderDate = (data['orderDate'] as Timestamp?)?.toDate();

    return Scaffold(
      appBar: AppBar( 
        title: Text('Chi tiết Đơn hàng #${widget.orderId.substring(0, 8).toUpperCase()}'),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Khách hàng ID: ${data['userId'] ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
                    Text('Ngày đặt: ${orderDate?.day}/${orderDate?.month}/${orderDate?.year}', style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('Tổng tiền: ${(data['totalAmount'] as num).toStringAsFixed(0)} VNĐ', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.pink)),
                    const SizedBox(height: 8),
                    Text('Địa chỉ giao hàng: ${data['shippingAddress'] ?? 'N/A'}'),
                    Text('Phương thức thanh toán: ${data['paymentMethod'] ?? 'N/A'}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text('Cập nhật Trạng thái:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            DropdownButton<String>(
              value: _currentStatus,
              isExpanded: true,
              items: _statusOptions.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _currentStatus = newValue;
                  });
                }
              },
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: _isSaving ? null : _updateStatus,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                child: _isSaving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)) : const Text('Lưu Trạng thái mới'),
              ),
            ),
            const SizedBox(height: 30),

            const Text('Các mặt hàng trong đơn:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ...items.map((item) {
              final price = (item['priceAtTime'] as num?)?.toDouble() ?? 0.0;
              final quantity = item['quantity'] ?? 0;
              return ListTile(
                title: Text(item['productName'] ?? 'Sản phẩm không tên'),
                subtitle: Text('Đơn giá: ${price.toStringAsFixed(0)} VNĐ'),
                trailing: Text('SL: $quantity', style: const TextStyle(fontWeight: FontWeight.bold)),
              );
            }),
          ],
        ),
      ),
    );
  }
}