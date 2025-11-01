import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:di_dong_trang_suc/models/product.dart';
import 'package:di_dong_trang_suc/services/cart_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedQuantity = 1;

  @override
  Widget build(BuildContext context) {
    final maxQuantity = widget.product.stockQuantity;
    final isOutOfStock = maxQuantity <= 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.name),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh sản phẩm
            (widget.product.imageUrls.isNotEmpty)
                ? Image.network(
                    widget.product.imageUrls.first,
                    height: 300,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : const SizedBox(
                    height: 300,
                    child: Center(
                      child: Icon(Icons.diamond_outlined,
                          size: 100, color: Colors.grey),
                    ),
                  ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.product.basePrice.toStringAsFixed(0)} VNĐ',
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink),
                  ),
                  const SizedBox(height: 16),

                  // Thông tin tồn kho
                  Text(
                    isOutOfStock 
                        ? 'Tình trạng: Hết hàng' 
                        : 'Tồn kho: ${widget.product.stockQuantity}',
                    style: TextStyle(
                      color: maxQuantity > 5 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Mô tả sản phẩm:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(widget.product.description),
                  const SizedBox(height: 20),

                  // TODO: Biến thể sản phẩm (Kích thước, Màu sắc)
                  // TODO: Đánh giá và nhận xét
                ],
              ),
            ),
          ],
        ),
      ),

      // Thanh công cụ dưới cùng (thêm giỏ hàng)
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // --- Quản lý số lượng ---
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline,
                      color: Colors.pink, size: 28),
                  onPressed: isOutOfStock || _selectedQuantity <= 1 ? null : () { // Vô hiệu hóa nút nếu hết hàng hoặc SL=1
                    setState(() {
                      _selectedQuantity--;
                    });
                  },
                ),

                Text(
                  '$_selectedQuantity',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),

                IconButton(
                  icon: const Icon(Icons.add_circle_outline,
                      color: Colors.pink, size: 28),
                  onPressed: isOutOfStock || _selectedQuantity >= maxQuantity ? null : () { // Vô hiệu hóa nút nếu hết hàng hoặc đạt max tồn kho
                    setState(() {
                      _selectedQuantity++;
                    });
                  },
                ),
              ],
            ),
            
            const Spacer(),

            // --- Nút thêm vào giỏ hàng ---
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isOutOfStock ? Colors.grey : Colors.pink, // Đổi màu nếu hết hàng
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              // VÔ HIỆU HÓA NÚT KHI HẾT HÀNG
              onPressed: isOutOfStock ? null : () {
                final cartService = Provider.of<CartService>(context, listen: false);
                
                // SỬA LỖI: Đổi tên hàm từ addToCart thành addItem
                cartService.addItem(widget.product, _selectedQuantity); 

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã thêm vào giỏ hàng!')),
                );
              },
              icon: Icon(Icons.shopping_cart_outlined,
                  color: Colors.white),
              label: Text(
                isOutOfStock ? 'Hết hàng' : 'Thêm vào giỏ',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}