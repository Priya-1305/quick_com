import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final int price;
  final String imageUrl;
  final List<String> availableRegions;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.availableRegions,
  });

  // Factory constructor to create a ProductModel from Firestore document
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id,
      name: data['name'] ?? '',
      price: data['price'] ?? 0,
      imageUrl: data['imageUrl'] ?? 'https://picsum.photos/200',
      availableRegions: List<String>.from(data['availableRegions'] ?? []),
    );
  }

  // Convert ProductModel to Map for Firestore (if needed for adding products)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'availableRegions': availableRegions,
    };
  }
}
