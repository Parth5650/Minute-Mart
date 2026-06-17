import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/product_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Orders'),
      ),
      body: user == null
          ? const Center(child: Text('Please sign in to view orders'))
          : _OrdersList(userId: user.id),
    );
  }
}

class _OrdersList extends ConsumerWidget {
  final String userId;
  const _OrdersList({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(userOrdersProvider(userId));
    return ordersAsync.when(
      data: (orders) {
        if (orders.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long, size: AppSizes.iconXXL, color: AppColors.textSecondary),
                  const SizedBox(height: AppSizes.paddingL),
                  Text('No orders yet', style: AppTextStyles.heading3, textAlign: TextAlign.center),
                  const SizedBox(height: AppSizes.paddingS),
                  Text('Your completed orders will appear here.', style: AppTextStyles.body2, textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          itemBuilder: (context, index) {
            final order = orders[index];
            return ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusM)),
              tileColor: AppColors.surface,
              title: Text('Order #${order.id.substring(0, 6)}', style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${order.items.length} items • ₹${order.amount.toStringAsFixed(2)}',
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  _OrderNamesPreview(items: order.items),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(order.status, style: AppTextStyles.caption.copyWith(color: AppColors.secondary)),
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(order.createdAt),
                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(height: AppSizes.paddingS),
          itemCount: orders.length,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Failed to load orders: $e')),
    );
  }

  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}

class _OrderNamesPreview extends StatefulWidget {
  final List<dynamic> items; // expecting List<CartItemModel>
  const _OrderNamesPreview({required this.items});

  @override
  State<_OrderNamesPreview> createState() => _OrderNamesPreviewState();
}

class _OrderNamesPreviewState extends State<_OrderNamesPreview> {
  late Future<String> _namesFuture;

  @override
  void initState() {
    super.initState();
    _namesFuture = _loadNames();
  }

  Future<String> _loadNames() async {
    // If names are present, use them; otherwise fetch from products
    final names = <String>[];
    for (final dynamic item in widget.items) {
      try {
        final name = (item as dynamic).productName as String?;
        if (name != null && name.trim().isNotEmpty) {
          names.add(name);
          continue;
        }
      } catch (_) {}
      try {
        final productId = (item as dynamic).productId as String;
        final snap = await FirebaseFirestore.instance.collection('products').doc(productId).get();
        final fetchedName = (snap.data()?['name'] ?? '') as String;
        if (fetchedName.isNotEmpty) names.add(fetchedName);
      } catch (_) {}
    }
    if (names.isEmpty) return 'Items unavailable';
    return names.take(3).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _namesFuture,
      builder: (context, snapshot) {
        final text = snapshot.data ?? 'Loading items…';
        return Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body2,
        );
      },
    );
  }
}


