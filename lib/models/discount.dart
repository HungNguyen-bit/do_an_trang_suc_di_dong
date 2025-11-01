// lib/models/discount.dart
import 'package:cloud_firestore/cloud_firestore.dart';

// ĐỊNH NGHĨA ENUM BỊ THIẾU
enum DiscountType {
  percentage, // Theo phần trăm
  fixed,      // Theo số tiền cố định
}

class Discount {
  final String? id;
  final String code;
  final DiscountType type;
  final double value;
  final int maxUses;
  final DateTime startDate;
  final DateTime endDate;
  final double? minimumOrderAmount;
  final double? maximumDiscountAmount;
  final int usedCount;
  
  Discount({
    this.id,
    required this.code,
    required this.type,
    required this.value,
    required this.startDate,
    required this.endDate,
    required this.maxUses,
    this.minimumOrderAmount,
    this.maximumDiscountAmount,
    required this.usedCount,
  });

  // HÀM CHUYỂN ĐỔI TỪ FIRESTORE (Để hiển thị danh sách)
  factory Discount.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    
    // Logic chuyển đổi Enum từ String/Index
    DiscountType type;
    if (data['type'] is int) {
        type = DiscountType.values[data['type']];
    } else {
        type = data['type'] == 'percentage' ? DiscountType.percentage : DiscountType.fixed;
    }

    return Discount(
        id: doc.id,
        code: data['code'] ?? '',
        type: type,
        value: (data['value'] as num?)?.toDouble() ?? 0.0,
        startDate: (data['startDate'] as Timestamp).toDate(),
        endDate: (data['endDate'] as Timestamp).toDate(),
        maxUses: data['maxUses'] ?? 0,
        minimumOrderAmount: (data['minimumOrderAmount'] as num?)?.toDouble(),
        maximumDiscountAmount: (data['maximumDiscountAmount'] as num?)?.toDouble(),
        usedCount: data['usedCount'] ?? 0,
    );
  }
  
  // HÀM CHUYỂN ĐỔI SANG MAP (Để tạo mới)
  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'type': type.name, // Lưu Enum dưới dạng String
      'value': value,
      'startDate': startDate,
      'endDate': endDate,
      'maxUses': maxUses,
      'minimumOrderAmount': minimumOrderAmount,
      'maximumDiscountAmount': maximumDiscountAmount,
      'usedCount': usedCount,
    };
  }
}