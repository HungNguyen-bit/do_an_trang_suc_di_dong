import 'package:di_dong_trang_suc/models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, required this.quantity});

  double get total => product.basePrice * quantity;
}