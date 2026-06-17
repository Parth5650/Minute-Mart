import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class AdminProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'products';

  // Get all products with optional category filter
  Stream<List<ProductModel>> getProducts({String? categoryId}) {
    if (categoryId != null && categoryId.isNotEmpty) {
      return _firestore
          .collection(_collection)
          .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) {
              final data = doc.data();
              data['id'] = doc.id; // Ensure ID is set
              return ProductModel.fromMap(data);
            })
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
    }
    
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) {
              final data = doc.data();
              data['id'] = doc.id; // Ensure ID is set
              return ProductModel.fromMap(data);
            })
            .toList());
  }

  // Get product by ID
  Future<ProductModel?> getProductById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id; // Ensure ID is set
        return ProductModel.fromMap(data);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get product: $e');
    }
  }

  // Add new product
  Future<String> addProduct(ProductModel product) async {
    try {
      final docRef = await _firestore.collection(_collection).add(product.toMap());
      
      // Update the document with its own ID
      await docRef.update({'id': docRef.id});
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add product: $e');
    }
  }

  // Update product
  Future<void> updateProduct(ProductModel product) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(product.id)
          .update(product.copyWith(updatedAt: DateTime.now()).toMap());
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  // Delete product
  Future<void> deleteProduct(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  // Toggle product availability
  Future<void> toggleProductAvailability(String id, bool isAvailable) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        'isAvailable': isAvailable,
        'updatedAt': DateTime.now(),
      });
    } catch (e) {
      throw Exception('Failed to toggle product availability: $e');
    }
  }

  // Toggle product featured status
  Future<void> toggleProductFeatured(String id, bool isFeatured) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        'isFeatured': isFeatured,
        'updatedAt': DateTime.now(),
      });
    } catch (e) {
      throw Exception('Failed to toggle product featured status: $e');
    }
  }

  // Update product stock
  Future<void> updateProductStock(String id, int stockQuantity) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        'stockQuantity': stockQuantity,
        'isAvailable': stockQuantity > 0,
        'updatedAt': DateTime.now(),
      });
    } catch (e) {
      throw Exception('Failed to update product stock: $e');
    }
  }

  // Bulk update products category (when category name changes)
  Future<void> updateProductsCategory(String categoryId, String categoryName) async {
    try {
      final productsSnapshot = await _firestore
          .collection(_collection)
          .where('categoryId', isEqualTo: categoryId)
          .get();

      if (productsSnapshot.docs.isNotEmpty) {
        final batch = _firestore.batch();
        
        for (final doc in productsSnapshot.docs) {
          batch.update(doc.reference, {
            'categoryName': categoryName,
            'updatedAt': DateTime.now(),
          });
        }
        
        await batch.commit();
      }
    } catch (e) {
      throw Exception('Failed to update products category: $e');
    }
  }

  // Delete products by category (when category is deleted)
  Future<void> deleteProductsByCategory(String categoryId) async {
    try {
      final productsSnapshot = await _firestore
          .collection(_collection)
          .where('categoryId', isEqualTo: categoryId)
          .get();

      if (productsSnapshot.docs.isNotEmpty) {
        final batch = _firestore.batch();
        
        for (final doc in productsSnapshot.docs) {
          batch.delete(doc.reference);
        }
        
        await batch.commit();
      }
    } catch (e) {
      throw Exception('Failed to delete products by category: $e');
    }
  }

  // Get products count by category
  Future<Map<String, int>> getProductsCountByCategory() async {
    try {
      final productsSnapshot = await _firestore.collection(_collection).get();
      final Map<String, int> categoryCount = {};

      for (final doc in productsSnapshot.docs) {
        final categoryId = doc.data()['categoryId'] as String?;
        if (categoryId != null) {
          categoryCount[categoryId] = (categoryCount[categoryId] ?? 0) + 1;
        }
      }

      return categoryCount;
    } catch (e) {
      return {};
    }
  }

  // Search products by name
  Stream<List<ProductModel>> searchProducts(String searchTerm, {String? categoryId}) {
    // For search, we'll get all products and filter client-side to avoid complex indexes
    return getProducts(categoryId: categoryId)
        .map((products) => products
            .where((product) => 
                product.name.toLowerCase().contains(searchTerm.toLowerCase()) ||
                product.description.toLowerCase().contains(searchTerm.toLowerCase()))
            .toList());
  }

  // Get low stock products (stock <= threshold)
  Stream<List<ProductModel>> getLowStockProducts({int threshold = 10}) {
    return _firestore
        .collection(_collection)
        .where('stockQuantity', isLessThanOrEqualTo: threshold)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.data()))
            .toList()
          ..sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity)));
  }

  // Get featured products
  Stream<List<ProductModel>> getFeaturedProducts() {
    return _firestore
        .collection(_collection)
        .where('isFeatured', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.data()))
            .where((product) => product.isAvailable)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  // Check if product name already exists (for validation)
  Future<bool> productNameExists(String name, {String? excludeId}) async {
    try {
      var query = _firestore
          .collection(_collection)
          .where('name', isEqualTo: name);

      final snapshot = await query.get();
      
      if (excludeId != null) {
        return snapshot.docs.any((doc) => doc.id != excludeId);
      }
      
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Get products statistics
  Future<Map<String, dynamic>> getProductsStatistics() async {
    try {
      final productsSnapshot = await _firestore.collection(_collection).get();
      final products = productsSnapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data()))
          .toList();

      return {
        'totalProducts': products.length,
        'availableProducts': products.where((p) => p.isAvailable).length,
        'featuredProducts': products.where((p) => p.isFeatured).length,
        'outOfStockProducts': products.where((p) => p.stockQuantity == 0).length,
        'lowStockProducts': products.where((p) => p.stockQuantity > 0 && p.stockQuantity <= 10).length,
        'totalValue': products.fold<double>(0, (total, p) => total + (p.price * p.stockQuantity)),
      };
    } catch (e) {
      return {
        'totalProducts': 0,
        'availableProducts': 0,
        'featuredProducts': 0,
        'outOfStockProducts': 0,
        'lowStockProducts': 0,
        'totalValue': 0.0,
      };
    }
  }
}
