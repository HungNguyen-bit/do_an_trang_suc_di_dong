import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String productId;
  final String productName;
  final double priceAtTime;
  final int quantity;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.priceAtTime,
    required this.quantity,
  });

  factory OrderItem.fromMap(Map<String, dynamic> data) {
    return OrderItem(
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      priceAtTime: (data['priceAtTime'] as num?)?.toDouble() ?? 0.0,
      quantity: data['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'priceAtTime': priceAtTime,
      'quantity': quantity,
    };
  }
}

class Order {
  String? id; 
  final String userId;
  final double totalAmount;
  final String shippingAddress;
  final String paymentMethod;
  String status;
  final List<OrderItem> items;
  final DateTime orderDate;
  String? qrCodeUrl; // Thêm trường QR code để fix PaymentQRScreen

  Order({
    this.id,
    required this.userId,
    required this.totalAmount,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.status,
    required this.items,
    required this.orderDate,
    this.qrCodeUrl,
  });

  factory Order.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>? ?? {};
    
    List<OrderItem> itemsList = (data['items'] as List<dynamic>?)
        ?.map((itemMap) => OrderItem.fromMap(itemMap as Map<String, dynamic>))
        .toList() ?? [];

    Timestamp? orderTimestamp = data['orderDate'] as Timestamp?;

    return Order(
      id: doc.id,
      userId: data['userId'] ?? '',
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
      shippingAddress: data['shippingAddress'] ?? '',
      paymentMethod: data['paymentMethod'] ?? '',
      status: data['status'] ?? 'Pending',
      items: itemsList,
      orderDate: orderTimestamp?.toDate() ?? DateTime.now(),
      qrCodeUrl: data['qrCodeUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'totalAmount': totalAmount,
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod,
      'status': status,
      'items': items.map((item) => item.toMap()).toList(),
      'orderDate': Timestamp.fromDate(orderDate), // Lưu dưới dạng Timestamp
      'qrCodeUrl': qrCodeUrl,
    };
  }
}