import '../services/firestore_service.dart';
import '../models/product_model.dart';

class ProductRepository {
  final FirestoreService _firestoreService;

  ProductRepository({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  Stream<List<ProductModel>> getProductsByRegion(String region) =>
      _firestoreService.getProductsByRegion(region);
}
