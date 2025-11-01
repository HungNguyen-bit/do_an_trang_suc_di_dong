import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io'; 
import 'package:di_dong_trang_suc/models/product.dart';
import 'package:di_dong_trang_suc/models/order.dart' as model; 
// ...existing code...

class FirestoreService {

  Future<double> calculateDailyRevenue(int year, int month, int day) async {
    final startOfDay = DateTime(year, month, day, 0, 0, 0);
    final endOfDay = DateTime(year, month, day, 23, 59, 59, 999);
    final snapshot = await _db.collection('orders')
        .where('status', isEqualTo: 'Delivered')
        .where('orderDate', isGreaterThanOrEqualTo: startOfDay)
        .where('orderDate', isLessThanOrEqualTo: endOfDay)
        .get();
    double totalRevenue = 0.0;
    for (var doc in snapshot.docs) {
      final data = doc.data();
      totalRevenue += (data['totalAmount'] as num?)?.toDouble() ?? 0.0;
    }
    return totalRevenue;
  }

  Future<double> calculateYearlyRevenue(int year) async {
    final startOfYear = DateTime(year, 1, 1);
    final endOfYear = DateTime(year + 1, 1, 1);
    final snapshot = await _db.collection('orders')
        .where('status', isEqualTo: 'Delivered')
        .where('orderDate', isGreaterThanOrEqualTo: startOfYear)
        .where('orderDate', isLessThan: endOfYear)
        .get();
    double totalRevenue = 0.0;
    for (var doc in snapshot.docs) {
      final data = doc.data();
      totalRevenue += (data['totalAmount'] as num?)?.toDouble() ?? 0.0;
    }
    return totalRevenue;
  }
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // =================================== HÀM UPLOAD ẢNH ====================================

  Future<String> uploadImage(File imageFile, String productId) async {
    final fileName = 'product_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final storageRef = _storage.ref().child('products/$productId/$fileName');

    final uploadTask = storageRef.putFile(imageFile);

    final snapshot = await uploadTask.whenComplete(() {});
    final downloadUrl = await snapshot.ref.getDownloadURL();
    
    return downloadUrl;
  }

  // =================================== QUẢN LÝ SẢN PHẨM ====================================

  Stream<List<Product>> getProducts() {
    return _db.collection('products')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList(); 
    });
  }

  Future<void> addProduct(Product product) {
    return _db.collection('products').add(product.toMap());
  }

  Future<void> updateProduct(Product product) {
    return _db.collection('products').doc(product.id).update(product.toMap());
  }

  Future<void> deleteProduct(String productId) async {
    await _db.collection('products').doc(productId).delete();
  }

  // =================================== QUẢN LÝ NGƯỜI DÙNG & PHÂN QUYỀN ====================================

  Future<DocumentSnapshot> getUserData(String uid) {
    return _db.collection('users').doc(uid).get();
  }

  Future<void> createUserRecord(String uid, String email, String role) {
    return _db.collection('users').doc(uid).set({
      'email': email,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
  
  // =================================== XỬ LÝ ĐẶT HÀNG (USER) ====================================

  Future<void> placeOrder(model.Order order) async {
    final batch = _db.batch();

    final orderRef = _db.collection('orders').doc();
    batch.set(orderRef, order.toMap());

    for (var item in order.items) {
      final productRef = _db.collection('products').doc(item.productId);
      
      batch.update(productRef, {
        'stockQuantity': FieldValue.increment(-item.quantity),
      });
    }

    await batch.commit();
  }
  
  Stream<List<model.Order>> getCurrentUserOrders() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return Stream.value([]);
    }
    return _db.collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => model.Order.fromFirestore(doc)).toList());
  }

  // =================================== QUẢN LÝ ĐƠN HÀNG (ADMIN) ====================================

  Stream<QuerySnapshot> getAllOrders() {
    return _db.collection('orders').orderBy('orderDate', descending: true).snapshots();
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) {
    return _db.collection('orders').doc(orderId).update({
      'status': newStatus,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  // =================================== THỐNG KÊ (ANALYTICS) ====================================
  
  Future<double> calculateMonthlyRevenue(int year, int month) async {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = (month < 12) ? DateTime(year, month + 1, 1) : DateTime(year + 1, 1, 1);
    
    final snapshot = await _db.collection('orders')
        .where('status', isEqualTo: 'Delivered')
        .where('orderDate', isGreaterThanOrEqualTo: startOfMonth)
        .where('orderDate', isLessThan: endOfMonth)
        .get();

    double totalRevenue = 0.0;
    for (var doc in snapshot.docs) {
      final data = doc.data();
      totalRevenue += (data['totalAmount'] as num?)?.toDouble() ?? 0.0;
    }
    return totalRevenue;
  }
  
  Future<int> getOrderStatusCount(String status) async {
    final snapshot = await _db.collection('orders')
        .where('status', isEqualTo: status)
        .get();
    return snapshot.docs.length;
  }
  
  // =================================== QUẢN LÝ VOUCHER (MÃ GIẢM GIÁ) ====================================

  Future<DocumentSnapshot?> getVoucherByCode(String code) async {
      final result = await _db.collection('vouchers')
          .where('code', isEqualTo: code)
          .limit(1)
          .get();
      
      return result.docs.isNotEmpty ? result.docs.first : null;
  }
  // =================================== HÀM LẤY BANNERS (BỊ THIẾU) ====================================
  Stream<List<Map<String, String>>> getBanners() {
    // Giả định banners được lưu trong collection 'banners'
    return _db.collection('banners').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        
        // Cần đảm bảo các key ('image', 'title', 'subtitle') khớp với các trường trong Firebase
        return {
          'image': data['image'] as String? ?? '',
          'title': data['title'] as String? ?? 'Chưa có tiêu đề',
          'subtitle': data['subtitle'] as String? ?? 'Chưa có mô tả',
        };
      }).toList();
    });
  }
}