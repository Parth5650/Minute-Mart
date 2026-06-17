import 'cart_item_model.dart';

class OrderModel {
  final String id;
  final List<CartItemModel> items;
  final double amount;
  final String status; // completed, failed, pending
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.items,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'status': status,
      'createdAt': createdAt,
      'items': items.map((e) => e.toMap()).toList(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    final itemsList = (map['items'] as List<dynamic>? ?? [])
        .map((e) => CartItemModel.fromMap(Map<String, dynamic>.from(e), ''))
        .toList();
    return OrderModel(
      id: id,
      items: itemsList,
      amount: (map['amount'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'completed',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
    );
  }
}


