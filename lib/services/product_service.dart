import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class ProductService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Collection references
  static final CollectionReference _categoriesCollection = 
      _firestore.collection('categories');
  static final CollectionReference _productsCollection = 
      _firestore.collection('products');

  // CATEGORY OPERATIONS
  
  /// Get all active categories ordered by order field
  static Stream<List<CategoryModel>> getCategories() {
    return _categoriesCollection
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final categories = snapshot.docs
              .map((doc) => CategoryModel.fromMap(doc.data() as Map<String, dynamic>))
              .toList();
          // Sort in memory to avoid index requirement
          categories.sort((a, b) => a.order.compareTo(b.order));
          return categories;
        });
  }

  /// Get category by ID
  static Future<CategoryModel?> getCategoryById(String categoryId) async {
    try {
      final doc = await _categoriesCollection.doc(categoryId).get();
      if (doc.exists) {
        return CategoryModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get category: $e');
    }
  }

  /// Add a new category
  static Future<void> addCategory(CategoryModel category) async {
    try {
      await _categoriesCollection.doc(category.id).set(category.toMap());
    } catch (e) {
      throw Exception('Failed to add category: $e');
    }
  }

  // PRODUCT OPERATIONS

  /// Get all available products
  static Stream<List<ProductModel>> getProducts() {
    return _productsCollection
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final products = snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data() as Map<String, dynamic>))
              .toList();
          // Sort in memory to avoid index requirement
          products.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return products;
        });
  }

  /// Get products by category
  static Stream<List<ProductModel>> getProductsByCategory(String categoryId) {
    return _productsCollection
        .where('categoryId', isEqualTo: categoryId)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final products = snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data() as Map<String, dynamic>))
              .toList();
          // Sort in memory to avoid index requirement
          products.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return products;
        });
  }

  /// Get featured products
  static Stream<List<ProductModel>> getFeaturedProducts() {
    return _productsCollection
        .where('isFeatured', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final products = snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data() as Map<String, dynamic>))
              .toList();
          // Sort in memory and limit to avoid index requirement
          products.sort((a, b) => b.rating.compareTo(a.rating));
          return products.take(10).toList();
        });
  }

  /// Get product by ID
  static Future<ProductModel?> getProductById(String productId) async {
    try {
      final doc = await _productsCollection.doc(productId).get();
      if (doc.exists) {
        return ProductModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get product: $e');
    }
  }

  /// Search products by name or description
  static Stream<List<ProductModel>> searchProducts(String query) {
    if (query.isEmpty) {
      return Stream.value([]);
    }

    // Convert query to lowercase for case-insensitive search
    final lowerQuery = query.toLowerCase();
    
    return _productsCollection
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.data() as Map<String, dynamic>))
            .where((product) => 
                product.name.toLowerCase().contains(lowerQuery) ||
                product.description.toLowerCase().contains(lowerQuery) ||
                product.tags.any((tag) => tag.toLowerCase().contains(lowerQuery)) ||
                product.categoryName.toLowerCase().contains(lowerQuery))
            .toList());
  }

  /// Advanced search with filters
  static Stream<List<ProductModel>> searchProductsWithFilters({
    required String query,
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    bool? isFeatured,
    List<String>? tags,
  }) {
    Query queryRef = _productsCollection.where('isAvailable', isEqualTo: true);

    // Apply filters
    if (categoryId != null && categoryId.isNotEmpty) {
      queryRef = queryRef.where('categoryId', isEqualTo: categoryId);
    }

    if (minPrice != null) {
      queryRef = queryRef.where('price', isGreaterThanOrEqualTo: minPrice);
    }

    if (maxPrice != null) {
      queryRef = queryRef.where('price', isLessThanOrEqualTo: maxPrice);
    }

    if (minRating != null) {
      queryRef = queryRef.where('rating', isGreaterThanOrEqualTo: minRating);
    }

    if (isFeatured != null) {
      queryRef = queryRef.where('isFeatured', isEqualTo: isFeatured);
    }

    return queryRef.snapshots().map((snapshot) {
      List<ProductModel> products = snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      // Apply text search filter
      if (query.isNotEmpty) {
        final lowerQuery = query.toLowerCase();
        products = products.where((product) => 
            product.name.toLowerCase().contains(lowerQuery) ||
            product.description.toLowerCase().contains(lowerQuery) ||
            product.tags.any((tag) => tag.toLowerCase().contains(lowerQuery)) ||
            product.categoryName.toLowerCase().contains(lowerQuery)).toList();
      }

      // Apply tags filter
      if (tags != null && tags.isNotEmpty) {
        products = products.where((product) => 
            product.tags.any((tag) => tags.contains(tag))).toList();
      }

      return products;
    });
  }

  /// Add a new product
  static Future<void> addProduct(ProductModel product) async {
    try {
      await _productsCollection.doc(product.id).set(product.toMap());
    } catch (e) {
      throw Exception('Failed to add product: $e');
    }
  }

  /// Update product
  static Future<void> updateProduct(ProductModel product) async {
    try {
      await _productsCollection.doc(product.id).update(product.toMap());
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  /// Delete product
  static Future<void> deleteProduct(String productId) async {
    try {
      await _productsCollection.doc(productId).delete();
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  /// Get products count by category
  static Future<int> getProductsCountByCategory(String categoryId) async {
    try {
      final snapshot = await _productsCollection
          .where('categoryId', isEqualTo: categoryId)
          .where('isAvailable', isEqualTo: true)
          .count()
          .get();
      return snapshot.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Get similar products (same category, excluding current product)
  static Stream<List<ProductModel>> getSimilarProducts(
    String productId, 
    String categoryId, 
    {int limit = 6}
  ) {
    return _productsCollection
        .where('categoryId', isEqualTo: categoryId)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final products = snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data() as Map<String, dynamic>))
              .where((product) => product.id != productId) // Exclude current product
              .toList();
          // Sort in memory and limit to avoid index requirement
          products.sort((a, b) => b.rating.compareTo(a.rating));
          return products.take(limit).toList();
        });
  }
}
