import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseInitHelper {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialize basic collections with proper structure
  static Future<void> initializeFirestore() async {
    try {
      // Check if collections exist and create basic structure if needed
      await _initializeCategories();
      await _initializeProducts();
      print('✅ Firestore initialized successfully');
    } catch (e) {
      print('❌ Error initializing Firestore: $e');
    }
  }

  static Future<void> _initializeCategories() async {
    try {
      final categoriesSnapshot = await _firestore.collection('categories').limit(1).get();
      if (categoriesSnapshot.docs.isEmpty) {
        // Create a sample category to establish the collection structure
        final now = DateTime.now();
        await _firestore.collection('categories').add({
          'id': '',
          'name': 'Sample Category',
          'description': 'This is a sample category - you can delete it later',
          'imageUrl': '',
          'order': now.millisecondsSinceEpoch,
          'isActive': true,
          'createdAt': now,
          'updatedAt': now,
        });
        print('✅ Categories collection initialized');
      }
    } catch (e) {
      print('⚠️ Categories collection may already exist');
    }
  }

  static Future<void> _initializeProducts() async {
    try {
      final productsSnapshot = await _firestore.collection('products').limit(1).get();
      if (productsSnapshot.docs.isEmpty) {
        // Create a sample product to establish the collection structure
        final now = DateTime.now();
        await _firestore.collection('products').add({
          'id': '',
          'name': 'Sample Product',
          'description': 'This is a sample product - you can delete it later',
          'price': 10.0,
          'discountPrice': null,
          'imageUrl': '',
          'imageUrls': [],
          'categoryId': 'sample',
          'categoryName': 'Sample Category',
          'unit': 'piece',
          'quantity': 1.0,
          'stockQuantity': 10,
          'isAvailable': true,
          'isFeatured': false,
          'rating': 0.0,
          'reviewCount': 0,
          'tags': [],
          'nutritionInfo': {},
          'createdAt': now,
          'updatedAt': now,
        });
        print('✅ Products collection initialized');
      }
    } catch (e) {
      print('⚠️ Products collection may already exist');
    }
  }

  /// Clear all sample data (call this after creating real data)
  static Future<void> clearSampleData() async {
    try {
      // Delete sample category
      final categories = await _firestore
          .collection('categories')
          .where('name', isEqualTo: 'Sample Category')
          .get();
      
      for (final doc in categories.docs) {
        await doc.reference.delete();
      }

      // Delete sample product
      final products = await _firestore
          .collection('products')
          .where('name', isEqualTo: 'Sample Product')
          .get();
      
      for (final doc in products.docs) {
        await doc.reference.delete();
      }

      print('✅ Sample data cleared');
    } catch (e) {
      print('❌ Error clearing sample data: $e');
    }
  }
}
