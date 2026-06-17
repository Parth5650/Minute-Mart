class CartItemModel {
  final String id; // document id in cart collection
  final String productId;
  final String productName;
  final String productImageUrl;
  final String categoryId;
  final String categoryName;
  final String unit; // kg, piece, etc.
  final double quantityPerUnit; // e.g., 1 kg, 500 ml
  final double price; // effective price per unit
  final int quantity; // number of units added to cart

  CartItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productImageUrl,
    required this.categoryId,
    required this.categoryName,
    required this.unit,
    required this.quantityPerUnit,
    required this.price,
    required this.quantity,
  });

  double get totalPrice => price * quantity;

  factory CartItemModel.fromMap(Map<String, dynamic> map, String id) {
    return CartItemModel(
      id: id,
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productImageUrl: map['productImageUrl'] ?? '',
      categoryId: map['categoryId'] ?? '',
      categoryName: map['categoryName'] ?? '',
      unit: map['unit'] ?? '',
      quantityPerUnit: (map['quantityPerUnit'] ?? 1.0).toDouble(),
      price: (map['price'] ?? 0.0).toDouble(),
      quantity: (map['quantity'] ?? 1).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productImageUrl': productImageUrl,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'unit': unit,
      'quantityPerUnit': quantityPerUnit,
      'price': price,
      'quantity': quantity,
      'updatedAt': DateTime.now(),
    };
  }
}


