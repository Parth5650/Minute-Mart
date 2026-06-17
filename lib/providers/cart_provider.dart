import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item_model.dart';
import '../services/cart_service.dart';
import 'auth_provider.dart';

final cartServiceProvider = Provider<CartService>((ref) => CartService());

final cartItemsProvider = StreamProvider<List<CartItemModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  final service = ref.watch(cartServiceProvider);
  if (user == null) return const Stream.empty();
  return service.watchCart(user.id);
});

final cartTotalProvider = Provider<double>((ref) {
  final itemsAsync = ref.watch(cartItemsProvider);
  return itemsAsync.maybeWhen(
    data: (items) => items.fold(0.0, (sum, it) => sum + it.totalPrice),
    orElse: () => 0.0,
  );
});
