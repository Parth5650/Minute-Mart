import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item_model.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _userCartCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('cart');
  }

  Stream<List<CartItemModel>> watchCart(String userId) {
    return _userCartCollection(userId).snapshots().map((snapshot) => snapshot.docs
        .map((doc) => CartItemModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  Future<void> addToCart({
    required String userId,
    required CartItemModel item,
  }) async {
    final cartRef = _userCartCollection(userId);
    // Enforce stock constraint based on current product stock and existing cart qty
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final productRef = _firestore.collection('products').doc(item.productId);
      final productSnap = await transaction.get(productRef);
      final stock = (productSnap.data()?['stockQuantity'] ?? 0) as int;

      final existing = await cartRef.where('productId', isEqualTo: item.productId).limit(1).get();
      int newQty = item.quantity;
      if (existing.docs.isNotEmpty) {
        final doc = existing.docs.first;
        final currentQty = (doc.data()['quantity'] ?? 0) as int;
        newQty = currentQty + item.quantity;
        if (newQty > stock) {
          throw Exception('Only $stock items available in stock');
        }
        transaction.update(doc.reference, {'quantity': newQty, 'updatedAt': DateTime.now()});
      } else {
        if (newQty > stock) {
          throw Exception('Only $stock items available in stock');
        }
        final newDoc = cartRef.doc();
        transaction.set(newDoc, item.toMap());
      }
    });
  }

  Future<void> updateQuantity({
    required String userId,
    required String cartItemId,
    required int quantity,
  }) async {
    await _userCartCollection(userId).doc(cartItemId).update({'quantity': quantity, 'updatedAt': DateTime.now()});
  }

  Future<void> removeFromCart({
    required String userId,
    required String cartItemId,
  }) async {
    await _userCartCollection(userId).doc(cartItemId).delete();
  }

  Future<void> clearCart(String userId) async {
    final batch = _firestore.batch();
    final items = await _userCartCollection(userId).get();
    for (final doc in items.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<double> computeTotal(String userId) async {
    final items = await _userCartCollection(userId).get();
    double total = 0;
    for (final doc in items.docs) {
      final data = doc.data();
      total += ((data['price'] ?? 0.0) as num).toDouble() * ((data['quantity'] ?? 0) as num).toInt();
    }
    return total;
  }

  Future<int> getProductStock(String productId) async {
    final doc = await _firestore.collection('products').doc(productId).get();
    return (doc.data()?['stockQuantity'] ?? 0) as int;
  }

  // Simulated payment + atomic stock decrement
  Future<void> payAndDecrementStock(String userId) async {
    // Read cart outside transaction (allowed), capture refs, quantities, and build order snapshot
    final cartQuery = await _userCartCollection(userId).get();
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> cartDocs = cartQuery.docs;

    // Build order items and compute amount BEFORE we delete anything
    final orderItems = cartDocs
        .map((d) => CartItemModel.fromMap(d.data(), d.id))
        .toList();
    double orderAmount = 0;
    for (final item in orderItems) {
      orderAmount += item.totalPrice;
    }

    await _firestore.runTransaction((transaction) async {
      // READ PHASE: read all product docs first
      final Map<String, int> productIdToStock = {};
      for (final doc in cartDocs) {
        final data = doc.data();
        final productId = data['productId'] as String;
        final qty = (data['quantity'] ?? 0) as int;
        if (qty <= 0) {
          throw Exception('Invalid quantity for product');
        }
        final productRef = _firestore.collection('products').doc(productId);
        final productSnap = await transaction.get(productRef);
        final stock = (productSnap.data()?['stockQuantity'] ?? 0) as int;
        if (stock < qty) {
          throw Exception('Insufficient stock for ${data['productName']}');
        }
        productIdToStock[productId] = stock;
      }

      // WRITE PHASE: update stocks then clear cart
      for (final doc in cartDocs) {
        final data = doc.data();
        final productId = data['productId'] as String;
        final qty = (data['quantity'] ?? 0) as int;
        final currentStock = productIdToStock[productId] ?? 0;
        final productRef = _firestore.collection('products').doc(productId);
        transaction.update(productRef, {
          'stockQuantity': currentStock - qty,
          'isAvailable': (currentStock - qty) > 0,
          'updatedAt': DateTime.now(),
        });
      }

      for (final doc in cartDocs) {
        transaction.delete(doc.reference);
      }
    });

    // After transaction success: create order document using captured snapshot
    final ordersRef = _firestore.collection('users').doc(userId).collection('orders');
    await ordersRef.add({
      'amount': orderAmount,
      'status': 'completed',
      'createdAt': DateTime.now(),
      'items': orderItems.map((e) => e.toMap()).toList(),
    });
  }
}


