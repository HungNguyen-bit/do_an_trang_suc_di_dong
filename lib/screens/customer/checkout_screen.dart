import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:di_dong_trang_suc/services/cart_service.dart';
import 'package:di_dong_trang_suc/services/firestore_service.dart'; // ĐÃ CÓ
import 'package:di_dong_trang_suc/screens/customer/order_status_screen.dart';
import 'package:di_dong_trang_suc/screens/customer/payment_qr_screen.dart';
import 'package:di_dong_trang_suc/models/order.dart' as model; // Sử dụng prefix
// ...existing code...

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // FINAL: Khai báo service instance
  late final FirestoreService _firestoreService; 

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController(text: '123 Đường A, Quận B, TP.HCM');
  final _discountController = TextEditingController(); 
  
  String _paymentMethod = 'COD';
  bool _isPlacingOrder = false; 
  
  double _discountAmount = 0; 
  String? _appliedDiscountCode; 

  @override
  void initState() {
    super.initState();
    // Khởi tạo service khi state bắt đầu
    _firestoreService = Provider.of<FirestoreService>(context, listen: false);
  }

  Future<void> _applyDiscount() async {
    if (_discountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập mã giảm giá')),
      );
      return;
    }

    try {
      final cartService = Provider.of<CartService>(context, listen: false);
      final currentTotal = cartService.totalAmount;
      
      // GỌI HÀM TÌM VOUCHER TỪ FIRESTORESERVICE
      final voucherDoc = await _firestoreService.getVoucherByCode(_discountController.text); 

      if (voucherDoc == null || !voucherDoc.exists) {
         throw Exception("Mã giảm giá không hợp lệ hoặc đã hết hạn.");
      }

      final data = voucherDoc.data() as Map<String, dynamic>?;
      final type = data?['type'] as String? ?? 'fixed';
      final value = (data?['value'] as num?)?.toDouble() ?? 0.0;
      final minAmount = (data?['minOrderAmount'] as num?)?.toDouble() ?? 0.0;

      if (currentTotal < minAmount) {
         throw Exception("Đơn hàng phải đạt tối thiểu ${minAmount.toStringAsFixed(0)} VNĐ.");
      }

      double calculatedDiscount = 0;
      if (type == 'percent') {
        calculatedDiscount = currentTotal * (value / 100);
      } else {
        calculatedDiscount = value;
      }

      setState(() {
        _discountAmount = calculatedDiscount;
        _appliedDiscountCode = _discountController.text;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Áp dụng mã giảm giá thành công: -${calculatedDiscount.toStringAsFixed(0)} VNĐ')),
      );
    } catch (e) {
       setState(() {
          _discountAmount = 0; // Reset giảm giá nếu lỗi
          _appliedDiscountCode = null;
       });
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Lỗi áp dụng: ${e.toString()}')),
       );
    }
  }

  @override
  void dispose() {
  _nameController.dispose();
  _phoneController.dispose();
  _addressController.dispose();
  _discountController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder(BuildContext context) async {
    if (_isPlacingOrder) return;

    final cartService = Provider.of<CartService>(context, listen: false);
    // 1. Kiểm tra Giỏ hàng và thông tin bắt buộc
    if (cartService.items.isEmpty ||
        _nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đầy đủ họ tên, số điện thoại, địa chỉ và đảm bảo giỏ hàng không trống.')),
      );
      return;
    }

    // 2. Lấy User ID thật
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lỗi: Vui lòng đăng nhập lại để đặt hàng.')),
      );
      return;
    }
    final userId = currentUser.uid;

    setState(() {
      _isPlacingOrder = true;
    });

    final finalTotal = cartService.totalAmount - _discountAmount;

    // 3. Tạo đối tượng Order (SỬ DỤNG model.Order)
    final newOrder = model.Order( 
      userId: userId, 
      totalAmount: finalTotal, // TỔNG SAU KHI GIẢM GIÁ
      shippingAddress: _addressController.text,
      paymentMethod: _paymentMethod,
      status: 'Pending',
      items: cartService.items.map((cartItem) => model.OrderItem( // SỬ DỤNG model.OrderItem
        productId: cartItem.product.id,
        productName: cartItem.product.name,
        priceAtTime: cartItem.product.basePrice,
        quantity: cartItem.quantity,
      )).toList(),
      orderDate: DateTime.now(),
      // Lưu thêm thông tin tên và sdt vào Firestore nếu cần (nên sửa cả FirestoreService nếu muốn lưu)
    );

    // 4. Thực hiện đặt hàng và xử lý lỗi
    try {
      // GỌI HÀM TỪ FIRESTORESERVICE
      await _firestoreService.placeOrder(newOrder); 
      cartService.clearCart(); 

      if (mounted) {
        print('ĐẶT HÀNG THÀNH CÔNG');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đặt hàng thành công! Đang chuyển hướng...')),
        );
        if (_paymentMethod == 'Chuyển khoản') {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => PaymentQRScreen(order: newOrder)),
            (Route<dynamic> route) => route.isFirst,
          );
        } else {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const OrderStatusScreen()),
            (Route<dynamic> route) => route.isFirst,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        // In lỗi chi tiết ra console để kiểm tra Rules
        print('LỖI GHI DỮ LIỆU/BATCH COMMIT FAILED: $e'); 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ĐẶT HÀNG THẤT BẠI. Lỗi chi tiết: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPlacingOrder = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartService = Provider.of<CartService>(context);
    final currentTotal = cartService.totalAmount;
    final finalTotal = currentTotal - _discountAmount;


    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        backgroundColor: Colors.pink,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Thông tin khách hàng', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Họ và tên',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Số điện thoại',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Địa chỉ nhận hàng',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tóm tắt Đơn hàng', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ...cartService.items.map((item) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${item.product.name} x${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w500)),
                      trailing: Text('${(item.product.basePrice * item.quantity).toStringAsFixed(0)} VNĐ', style: const TextStyle(color: Colors.pink)),
                    )).toList(),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tổng tiền hàng:', style: TextStyle(fontSize: 16)),
                        Text('${currentTotal.toStringAsFixed(0)} VNĐ', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Mã giảm giá', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _discountController,
                            decoration: InputDecoration(
                              border: const OutlineInputBorder(),
                              labelText: _appliedDiscountCode != null ? 'Mã: $_appliedDiscountCode' : 'Nhập mã giảm giá',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: _applyDiscount,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pink,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Áp dụng'),
                        ),
                      ],
                    ),
                    if (_discountAmount > 0) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Giảm giá ($_appliedDiscountCode):', style: const TextStyle(fontSize: 16, color: Colors.green)),
                          Text('-${_discountAmount.toStringAsFixed(0)} VNĐ', style: const TextStyle(fontSize: 16, color: Colors.green)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Phương thức Thanh toán', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    RadioListTile<String>(
                      title: const Text('Thanh toán khi nhận hàng (COD)'),
                      value: 'COD',
                      groupValue: _paymentMethod,
                      onChanged: (value) {
                        setState(() { _paymentMethod = value!; });
                      },
                    ),
                    RadioListTile<String>(
                      title: const Text('Chuyển khoản Ngân hàng'),
                      value: 'Chuyển khoản',
                      groupValue: _paymentMethod,
                      onChanged: (value) {
                        setState(() { _paymentMethod = value!; });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.pink.shade50,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tổng thanh toán:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      (_discountAmount > 0 ? finalTotal : currentTotal).toStringAsFixed(0) + ' VNĐ',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.pink),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: _isPlacingOrder ? null : () => _placeOrder(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pink,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          child: _isPlacingOrder
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text('Xác nhận Đặt hàng (${finalTotal.toStringAsFixed(0)} VNĐ)'),
        ),
      ),
    );
  }
}