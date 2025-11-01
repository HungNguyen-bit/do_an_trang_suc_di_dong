// lib/services/discount_service.dart

import 'package:di_dong_trang_suc/models/discount.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DiscountService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // LẤY TẤT CẢ MÃ GIẢM GIÁ (Dùng cho List)
  Stream<List<Discount>> getAllDiscounts() {
    return _db.collection('vouchers').snapshots().map((snapshot) {
        return snapshot.docs.map((doc) => Discount.fromFirestore(doc)).toList();
    });
  }
  
  // TẠO MÃ GIẢM GIÁ MỚI
  Future<void> createDiscount(Discount discount) async {
      // Dùng code làm ID để dễ dàng tìm kiếm
      await _db.collection('vouchers').doc(discount.code).set(discount.toMap());
  }
  
  // XÓA MÃ GIẢM GIÁ
  Future<void> deleteDiscount(String code) async {
      await _db.collection('vouchers').doc(code).delete();
  }
  
  // TODO: Hàm update Discount
}