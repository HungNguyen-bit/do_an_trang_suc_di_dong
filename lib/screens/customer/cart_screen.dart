import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:di_dong_trang_suc/services/cart_service.dart';
import 'package:di_dong_trang_suc/models/cart_item.dart';
import 'package:di_dong_trang_suc/screens/customer/checkout_screen.dart'; 

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartService = Provider.of<CartService>(context); 
    final cartItems = cartService.items;

    return Scaffold(
      appBar: AppBar(
        title: Text('Giỏ hàng (${cartService.totalItemsCount})'),
      ),
      body: cartItems.isEmpty
          ? const Center(child: Text('Giỏ hàng của bạn đang trống.'))
          : ListView.builder(
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return _buildCartItemTile(context, item, cartService);
              },
            ),
      bottomNavigationBar: cartItems.isEmpty ? null : _buildCheckoutBar(context, cartService),
    );
  }

  Widget _buildCartItemTile(BuildContext context, CartItem item, CartService cartService) {
    final productId = item.product.id; 

    return ListTile(
      leading: (item.product.imageUrls.isNotEmpty)
          ? Image.network(item.product.imageUrls.first, width: 50, height: 50, fit: BoxFit.cover)
          : const Icon(Icons.diamond_outlined),
      title: Text(item.product.name),
      subtitle: Text('Giá: ${item.product.basePrice.toStringAsFixed(0)} VNĐ'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: productId.isNotEmpty ? () => cartService.updateQuantity(productId, item.quantity - 1) : null,
          ),
          Text('${item.quantity}'),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: productId.isNotEmpty && item.quantity < item.product.stockQuantity
              ? () => cartService.updateQuantity(productId, item.quantity + 1)
              : null,
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: productId.isNotEmpty ? () => cartService.removeItem(productId) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutBar(BuildContext context, CartService cartService) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tổng tiền:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(
                '${cartService.totalAmount.toStringAsFixed(0)} VNĐ',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.pink),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: cartService.totalItemsCount > 0 ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CheckoutScreen()),
                );
              } : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,
              ),
              child: const Text('Tiến hành Đặt hàng (Checkout)'),
            ),
          ),
        ],
      ),
    );
  }
}