import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double basePrice;
  final String categoryId;
  final List<String> imageUrls;
  final double averageRating;
  final int stockQuantity;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.categoryId,
    required this.imageUrls,
    this.averageRating = 0.0,
    required this.stockQuantity,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    final documentId = doc.id;
    
    if (data == null) {
      throw Exception("Document data is null for ID: $documentId");
    }

    return Product(
      id: documentId,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      basePrice: (data['basePrice'] as num?)?.toDouble() ?? 0.0,
      categoryId: data['categoryId'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      averageRating: (data['averageRating'] as num?)?.toDouble() ?? 0.0,
      stockQuantity: data['stockQuantity'] as int? ?? 0,
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'basePrice': basePrice,
      'categoryId': categoryId,
      'imageUrls': imageUrls,
      'averageRating': averageRating,
      'stockQuantity': stockQuantity,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }
}