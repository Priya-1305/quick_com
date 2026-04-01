import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class DataSeeder {
  static final List<Map<String, dynamic>> _products = [
    {
      'name': 'Apple iPhone 15',
      'price': 79900,
      'imageUrl': 'https://picsum.photos/seed/iphone15/200',
      'availableRegions': ['Delhi', 'Mumbai', 'Bangalore'] // 1
    },
    {
      'name': 'Samsung Galaxy S24',
      'price': 74999,
      'imageUrl': 'https://picsum.photos/seed/s24/200',
      'availableRegions': ['Mumbai', 'Pune']
    },
    {
      'name': 'Nike Air Max',
      'price': 12995,
      'imageUrl': 'https://picsum.photos/seed/nike/200',
      'availableRegions': ['Delhi', 'Bangalore', 'Chennai'] // 2
    },
    {
      'name': 'Sony WH-1000XM5',
      'price': 29990,
      'imageUrl': 'https://picsum.photos/seed/sony/200',
      'availableRegions': ['Delhi', 'Mumbai', 'Hyderabad'] // 3
    },
    {
      'name': 'MacBook Air M2',
      'price': 99900,
      'imageUrl': 'https://picsum.photos/seed/macbook/200',
      'availableRegions': ['Mumbai', 'Bangalore']
    },
    {
      'name': 'Adidas Ultraboost',
      'price': 17999,
      'imageUrl': 'https://picsum.photos/seed/adidas/200',
      'availableRegions': ['Delhi', 'Chandigarh'] // 4
    },
    {
      'name': 'OnePlus 12',
      'price': 64999,
      'imageUrl': 'https://picsum.photos/seed/oneplus/200',
      'availableRegions': ['Delhi', 'Ahmedabad'] // 5
    },
    {
      'name': 'Levi\'s 501 Jeans',
      'price': 4599,
      'imageUrl': 'https://picsum.photos/seed/levis/200',
      'availableRegions': ['Mumbai', 'Kolkata']
    },
    {
      'name': 'Dell XPS 13',
      'price': 114990,
      'imageUrl': 'https://picsum.photos/seed/dell/200',
      'availableRegions': ['Bangalore', 'Hyderabad']
    },
    {
      'name': 'Kindle Paperwhite',
      'price': 13999,
      'imageUrl': 'https://picsum.photos/seed/kindle/200',
      'availableRegions': ['Delhi', 'Jaipur'] // 6
    },
    {
      'name': 'Ray-Ban Wayfarer',
      'price': 9890,
      'imageUrl': 'https://picsum.photos/seed/rayban/200',
      'availableRegions': ['Mumbai', 'Goa']
    },
    {
      'name': 'Fossil Gen 6',
      'price': 24995,
      'imageUrl': 'https://picsum.photos/seed/fossil/200',
      'availableRegions': ['Bangalore', 'Lucknow']
    },
    {
      'name': 'Bose QuietComfort',
      'price': 35900,
      'imageUrl': 'https://picsum.photos/seed/bose/200',
      'availableRegions': ['Delhi', 'Mumbai'] // 7
    },
    {
      'name': 'Canon EOS R6',
      'price': 215995,
      'imageUrl': 'https://picsum.photos/seed/canon/200',
      'availableRegions': ['Mumbai', 'Kochi']
    },
    {
      'name': 'GoPro Hero 12',
      'price': 45000,
      'imageUrl': 'https://picsum.photos/seed/gopro/200',
      'availableRegions': ['Bangalore', 'Indore']
    },
    {
      'name': 'Logitech MX Master 3',
      'price': 9495,
      'imageUrl': 'https://picsum.photos/seed/logitech/200',
      'availableRegions': ['Delhi', 'Gurgaon'] // 8
    },
    {
      'name': 'Razer BlackWidow',
      'price': 12999,
      'imageUrl': 'https://picsum.photos/seed/razer/200',
      'availableRegions': ['Delhi', 'Noida'] // 9
    },
    {
      'name': 'Secretlab Titan',
      'price': 42000,
      'imageUrl': 'https://picsum.photos/seed/secretlab/200',
      'availableRegions': ['Bangalore', 'Pune']
    },
    {
      'name': 'Philips Air Fryer',
      'price': 8999,
      'imageUrl': 'https://picsum.photos/seed/philips/200',
      'availableRegions': ['Delhi', 'Surat'] // 10
    },
    {
      'name': 'Instant Pot Duo',
      'price': 10500,
      'imageUrl': 'https://picsum.photos/seed/instantpot/200',
      'availableRegions': ['Mumbai', 'Nagpur']
    },
  ];

  static int get totalCount => _products.length;

  static Future<void> seedProducts() async {
    final CollectionReference products = FirebaseFirestore.instance.collection('products');
    
    debugPrint('Starting to seed products...');
    
    // Clear existing products to ensure fresh state (optional)
    final existing = await products.get();
    for (var doc in existing.docs) {
      await doc.reference.delete();
    }

    for (var product in _products) {
      try {
        await products.add(product);
        debugPrint('Added: ${product['name']}');
      } catch (e) {
        debugPrint('Error adding ${product['name']}: $e');
        rethrow;
      }
    }
    
    debugPrint('Seeding completed!');
  }
}
