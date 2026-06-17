import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../services/payment_service.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(cartItemsProvider);
    final total = ref.watch(cartTotalProvider);
    final cartService = ref.watch(cartServiceProvider);
    final paymentService = PaymentService(cartService);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
      ),
      body: itemsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('Your cart is empty'));
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSizes.paddingL),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSizes.paddingM),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.paddingM),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.background,
                              backgroundImage: item.productImageUrl.isNotEmpty ? NetworkImage(item.productImageUrl) : null,
                              child: item.productImageUrl.isEmpty ? const Icon(Icons.shopping_bag) : null,
                            ),
                            const SizedBox(width: AppSizes.paddingM),
                            // Middle content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.productName,
                                    style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Wrap(
                                          spacing: 10,
                                          runSpacing: 2,
                                          crossAxisAlignment: WrapCrossAlignment.center,
                                          children: [
                                            Text('₹${item.price.toStringAsFixed(2)} each', style: AppTextStyles.caption),
                                            Text('•', style: AppTextStyles.caption),
                                            Text('Qty: ${item.quantity}', style: AppTextStyles.caption),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                        padding: EdgeInsets.zero,
                                        onPressed: user == null ? null : () async {
                                          await cartService.removeFromCart(userId: user.id, cartItemId: item.id);
                                        },
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSizes.paddingM),
                            // Right controls and line total
                            ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 120),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                        padding: EdgeInsets.zero,
                                        onPressed: user == null ? null : () async {
                                          if (item.quantity > 1) {
                                            await cartService.updateQuantity(userId: user.id, cartItemId: item.id, quantity: item.quantity - 1);
                                          }
                                        },
                                        icon: const Icon(Icons.remove_circle_outline),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 6),
                                        child: Text(item.quantity.toString()),
                                      ),
                                      IconButton(
                                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                        padding: EdgeInsets.zero,
                                        onPressed: user == null ? null : () async {
                                          final stock = await cartService.getProductStock(item.productId);
                                          if (item.quantity + 1 > stock) {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Cannot add more than available stock')),
                                              );
                                            }
                                            return;
                                          }
                                          await cartService.updateQuantity(userId: user.id, cartItemId: item.id, quantity: item.quantity + 1);
                                        },
                                        icon: const Icon(Icons.add_circle_outline),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '₹${(item.price * item.quantity).toStringAsFixed(2)}',
                                    style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingL),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, -2)),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Total', style: AppTextStyles.caption),
                            Text('₹${total.toStringAsFixed(2)}', style: AppTextStyles.heading3.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSizes.paddingM),
                      Expanded(
                        flex: 3,
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: user == null ? null : () async {
                                  await _showBillSummary(context, ref);
                                },
                                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingM)),
                                child: const Text('View Bill'),
                              ),
                            ),
                            const SizedBox(width: AppSizes.paddingM),
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.payment),
                                label: const Text('Pay Now'),
                                onPressed: user == null ? null : () async {
                                  try {
                                    await paymentService.startCheckout(
                                      context: context,
                                      userId: user.id,
                                      amount: total,
                                      onSuccess: () async {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment done successfully')));
                                          Navigator.of(context).pop();
                                        }
                                      },
                                    );
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment failed: $e')));
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingM)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Failed to load cart')),
      ),
    );
  }
}

Future<void> _showBillSummary(BuildContext context, WidgetRef ref) async {
  final itemsAsync = ref.read(cartItemsProvider);
  final total = ref.read(cartTotalProvider);

  if (!context.mounted) return;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusL)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Padding(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Bill Summary', style: AppTextStyles.heading3),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.paddingM),
                  Expanded(
                    child: itemsAsync.when(
                      data: (items) => ListView.separated(
                        controller: controller,
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (_, i) {
                          final it = items[i];
                          return Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      it.productName,
                                      style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text('₹${it.price.toStringAsFixed(2)} x ${it.quantity}', style: AppTextStyles.caption),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSizes.paddingM),
                              Text('₹${(it.price * it.quantity).toStringAsFixed(2)}', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600)),
                            ],
                          );
                        },
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const Center(child: Text('Failed to load bill')),
                    ),
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Text('Total', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text('₹${total.toStringAsFixed(2)}', style: AppTextStyles.heading3.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}


