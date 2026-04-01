import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Fetch products filtered by the user's region.
  /// 
  /// This query uses `arrayContains` for efficient location-based filtering,
  /// minimizing read costs and data transfer.
  /// 
  /// Using a Stream enables real-time updates: the UI automatically refreshes
  /// whenever the Firestore data changes (price updates, new products, etc.).
  Stream<List<ProductModel>> getProductsByRegion(String region) {
    return _db
        .collection('products')
        .where('availableRegions', arrayContains: region)
        .snapshots()
        .map((snapshot) {
          // Map each document to a ProductModel instance
          return snapshot.docs
              .map((doc) => ProductModel.fromFirestore(doc))
              .toList();
        });
  }
}
