import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
// import '../services/cart_service.dart';
import '../models/cart_item_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';
import '../constants/app_constants.dart';
import '../providers/product_provider.dart';
import '../models/product_model.dart';
import '../widgets/product_card.dart';
import '../providers/favorites_provider.dart';
import 'package:share_plus/share_plus.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _selectedImageIndex = 0;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final similarProductsAsync = ref.watch(
      similarProductsProvider({
        'productId': widget.product.id,
        'categoryId': widget.product.categoryId,
      }),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.surface,
            flexibleSpace: FlexibleSpaceBar(background: _buildProductImages()),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
                },
                icon: const Icon(Icons.shopping_cart_outlined),
                tooltip: 'Cart',
              ),
              IconButton(
                onPressed: () async {
                  await ref.read(favoritesProvider.notifier).toggle(widget.product.id);
                  final isFav = ref.read(favoritesProvider).contains(widget.product.id);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isFav ? 'Added to favorites' : 'Removed from favorites')),
                  );
                },
                icon: Icon(
                  ref.watch(favoritesProvider).contains(widget.product.id)
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
              ),
              IconButton(
                onPressed: () {
                  final text = '${widget.product.name} - ${widget.product.formattedPrice}\n${widget.product.description}';
                  Share.share(text, subject: 'Check out this product');
                },
                icon: const Icon(Icons.share),
              ),
            ],
          ),

          // Product Details
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProductInfo(),
                  const Divider(),
                  _buildProductDescription(),
                  const Divider(),
                  _buildNutritionInfo(),
                ],
              ),
            ),
          ),

          // Similar Products
          if (similarProductsAsync.hasValue &&
              similarProductsAsync.value!.isNotEmpty)
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.background,
                padding: const EdgeInsets.all(AppSizes.paddingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Similar Products', style: AppTextStyles.heading3),
                    const SizedBox(height: AppSizes.paddingL),
                    SizedBox(
                      height: 280,
                      child: similarProductsAsync.when(
                        data: (products) => ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: products.length,
                          itemBuilder: (context, index) => Container(
                            width: 180,
                            margin: EdgeInsets.only(
                              right: index < products.length - 1
                                  ? AppSizes.paddingM
                                  : 0,
                            ),
                            child: ProductCard(
                              product: products[index],
                              onTap: () => _navigateToProductDetails(
                                context,
                                products[index],
                              ),
                            ),
                          ),
                        ),
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (_, __) => const SizedBox(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SliverToBoxAdapter(
            child: SizedBox(height: AppSizes.paddingXXL),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildProductImages() {
    final images = widget.product.imageUrls.isNotEmpty
        ? widget.product.imageUrls
        : [widget.product.imageUrl];

    return Stack(
      children: [
        PageView.builder(
          itemCount: images.length,
          onPageChanged: (index) {
            setState(() {
              _selectedImageIndex = index;
            });
          },
          itemBuilder: (context, index) {
            final imageUrl = images[index];
            return imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.background,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.background,
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        size: AppSizes.iconXXL,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : Container(
                    color: AppColors.background,
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      size: AppSizes.iconXXL,
                      color: AppColors.textSecondary,
                    ),
                  );
          },
        ),

        // Image indicators
        if (images.length > 1)
          Positioned(
            bottom: AppSizes.paddingL,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: images.asMap().entries.map((entry) {
                return Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _selectedImageIndex == entry.key
                        ? AppColors.surface
                        : AppColors.surface.withOpacity(0.4),
                  ),
                );
              }).toList(),
            ),
          ),

        // Badges
        Positioned(
          top: AppSizes.paddingXXL + kToolbarHeight,
          left: AppSizes.paddingL,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.product.hasDiscount)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingM,
                    vertical: AppSizes.paddingS,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                  child: Text(
                    '${widget.product.discountPercentage.toInt()}% OFF',
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.surface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductInfo() {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Name
          Text(widget.product.name, style: AppTextStyles.heading2),

          const SizedBox(height: AppSizes.paddingS),

          // Category and Stock
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: AppSizes.paddingS,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  widget.product.categoryName,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              if (widget.product.stockQuantity > 0)
                Text(
                  '${widget.product.stockQuantity} in stock',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                Text(
                  'Out of stock',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),

          const SizedBox(height: AppSizes.paddingL),

          // Price and Rating
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.product.hasDiscount)
                      Text(
                        widget.product.formattedOriginalPrice,
                        style: AppTextStyles.body1.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    Text(
                      widget.product.formattedPrice,
                      style: AppTextStyles.heading2.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'per ${widget.product.quantityWithUnit}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),

              // Rating and Reviews
              if (widget.product.rating > 0)
                Container(
                  padding: const EdgeInsets.all(AppSizes.paddingM),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star,
                            color: AppColors.secondary,
                            size: AppSizes.iconS,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.product.rating.toStringAsFixed(1),
                            style: AppTextStyles.body1.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${widget.product.reviewCount} reviews',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: AppSizes.paddingL),

          // Quantity Selector
          if (widget.product.isAvailable && widget.product.stockQuantity > 0)
            Row(
              children: [
                Text(
                  'Quantity:',
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: AppSizes.paddingL),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: _quantity > 1
                            ? () {
                                setState(() {
                                  _quantity--;
                                });
                              }
                            : null,
                        icon: const Icon(Icons.remove),
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.paddingM,
                        ),
                        child: Text(
                          _quantity.toString(),
                          style: AppTextStyles.body1.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _quantity < widget.product.stockQuantity
                            ? () {
                                setState(() {
                                  _quantity++;
                                });
                              }
                            : null,
                        icon: const Icon(Icons.add),
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildProductDescription() {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSizes.paddingM),
          Text(widget.product.description, style: AppTextStyles.body2),

          const SizedBox(height: AppSizes.paddingL),

          // Tags
          if (widget.product.tags.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tags',
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingM),
                Wrap(
                  spacing: AppSizes.paddingS,
                  runSpacing: AppSizes.paddingS,
                  children: widget.product.tags
                      .map(
                        (tag) => Chip(
                          label: Text(tag),
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          labelStyle: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildNutritionInfo() {
    if (widget.product.nutritionInfo.isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nutrition Information',
            style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSizes.paddingM),
          ...widget.product.nutritionInfo.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(entry.key, style: AppTextStyles.body2),
                  Text(
                    entry.value.toString(),
                    style: AppTextStyles.body2.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final totalPrice = widget.product.finalPrice * _quantity;

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Total Price
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total', style: AppTextStyles.caption),
                  Text(
                    '₹${totalPrice.toStringAsFixed(2)}',
                    style: AppTextStyles.heading3.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // Add to Cart Button
            Expanded(
              flex: 2,
              child:
                  widget.product.isAvailable && widget.product.stockQuantity > 0
                  ? ElevatedButton.icon(
                      onPressed: () async {
                        final user = ref.read(currentUserProvider);
                        if (user == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please log in to add items to cart',
                              ),
                            ),
                          );
                          return;
                        }
                        final service = ref.read(cartServiceProvider);
                        final item = CartItemModel(
                          id: '',
                          productId: widget.product.id,
                          productName: widget.product.name,
                          productImageUrl: widget.product.imageUrl,
                          categoryId: widget.product.categoryId,
                          categoryName: widget.product.categoryName,
                          unit: widget.product.unit,
                          quantityPerUnit: widget.product.quantity,
                          price: widget.product.finalPrice,
                          quantity: _quantity,
                        );
                        try {
                          await service.addToCart(userId: user.id, item: item);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Added $_quantity ${widget.product.name} to cart',
                              ),
                              action: SnackBarAction(
                                label: 'View Cart',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const CartScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to add to cart: $e'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.shopping_cart),
                      label: const Text('Add to Cart'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.paddingM,
                        ),
                      ),
                    )
                  : ElevatedButton(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.paddingM,
                        ),
                      ),
                      child: const Text('Out of Stock'),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToProductDetails(BuildContext context, ProductModel product) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(product: product),
      ),
    );
  }
}
