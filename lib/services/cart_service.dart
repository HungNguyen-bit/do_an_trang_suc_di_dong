import 'package:flutter/material.dart';
import 'package:di_dong_trang_suc/models/cart_item.dart';
import 'package:di_dong_trang_suc/models/product.dart';

class CartService extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  int get totalItemsCount {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalAmount {
    return _items.values.fold(0.0, (sum, item) => sum + item.total);
  }

  void addItem(Product product, int quantity) {
    if (_items.containsKey(product.id)) {
      _items.update(product.id, (existingItem) {
        existingItem.quantity += quantity;
        return existingItem;
      });
    } else {
      _items.putIfAbsent(
          product.id, () => CartItem(product: product, quantity: quantity));
    }
    notifyListeners(); 
  }

  void updateQuantity(String productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(productId);
      return;
    }
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity = newQuantity;
      notifyListeners();
    }
  }

  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}