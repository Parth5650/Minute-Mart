import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'categories';

  // Get all categories
  Stream<List<CategoryModel>> getCategories() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) {
              final data = doc.data();
              data['id'] = doc.id; // Ensure ID is set
              return CategoryModel.fromMap(data);
            })
            .toList());
  }

  // Get active categories only
  Stream<List<CategoryModel>> getActiveCategories() {
    return _firestore
        .collection(_collection)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) {
              final data = doc.data();
              data['id'] = doc.id; // Ensure ID is set
              return CategoryModel.fromMap(data);
            })
            .toList());
  }

  // Get category by ID
  Future<CategoryModel?> getCategoryById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id; // Ensure ID is set
        return CategoryModel.fromMap(data);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get category: $e');
    }
  }

  // Add new category
  Future<String> addCategory(CategoryModel category) async {
    try {
      final docRef = await _firestore.collection(_collection).add(category.toMap());
      
      // Update the document with its own ID
      await docRef.update({'id': docRef.id});
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add category: $e');
    }
  }

  // Update category
  Future<void> updateCategory(CategoryModel category) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(category.id)
          .update(category.copyWith(updatedAt: DateTime.now()).toMap());
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }

  // Delete category
  Future<void> deleteCategory(String id) async {
    try {
      // Check if there are products in this category
      final productsSnapshot = await _firestore
          .collection('products')
          .where('categoryId', isEqualTo: id)
          .limit(1)
          .get();

      if (productsSnapshot.docs.isNotEmpty) {
        throw Exception('Cannot delete category: It contains products. Please remove or reassign the products first.');
      }

      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }

  // Toggle category active status
  Future<void> toggleCategoryStatus(String id, bool isActive) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        'isActive': isActive,
        'updatedAt': DateTime.now(),
      });
    } catch (e) {
      throw Exception('Failed to toggle category status: $e');
    }
  }

  // Get next order number for new category
  Future<int> getNextOrderNumber() async {
    try {
      // Get current timestamp as order to avoid complex indexing
      return DateTime.now().millisecondsSinceEpoch;
    } catch (e) {
      return DateTime.now().millisecondsSinceEpoch;
    }
  }

  // Reorder categories
  Future<void> reorderCategories(List<CategoryModel> categories) async {
    try {
      final batch = _firestore.batch();
      final now = DateTime.now().millisecondsSinceEpoch;
      
      for (int i = 0; i < categories.length; i++) {
        final categoryRef = _firestore.collection(_collection).doc(categories[i].id);
        batch.update(categoryRef, {
          'order': now + i, // Use timestamp-based ordering
          'updatedAt': DateTime.now(),
        });
      }
      
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to reorder categories: $e');
    }
  }

  // Check if category name already exists (for validation)
  Future<bool> categoryNameExists(String name, {String? excludeId}) async {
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
}
