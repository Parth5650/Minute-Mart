import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../providers/product_provider.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../widgets/product_card.dart';
import 'product_details_screen.dart';
import 'search_screen.dart';
import '../providers/favorites_provider.dart';
import 'orders_screen.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  final CategoryModel? category;
  final String? title;

  const ProductsScreen({super.key, this.category, this.title});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = widget.category != null
        ? ref.watch(productsByCategoryProvider(widget.category!.id))
        : ref.watch(productsProvider);
    final sortOption = ref.watch(sortOptionProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: const Icon(
                Icons.shopping_bag,
                size: AppSizes.iconS,
                color: AppColors.surface,
              ),
            ),
            const SizedBox(width: AppSizes.paddingS),
            Expanded(
              child: Text(
                widget.title ?? widget.category?.name ?? 'All Products',
                style: AppTextStyles.heading3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OrdersScreen()),
              );
            },
            icon: const Icon(Icons.receipt_long),
            tooltip: 'Orders',
          ),
          IconButton(
            onPressed: () => _navigateToSearch(context),
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            color: AppColors.surface,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppColors.background,
              ),
              onChanged: (value) {
                setState(() {});
                if (value.trim().isNotEmpty) {
                  ref.read(searchQueryProvider.notifier).state = value.trim();
                }
              },
              onTap: () => _navigateToSearch(context),
              readOnly: true,
            ),
          ),

          // Products List
          Expanded(
            child: productsAsync.when(
              data: (products) {
                final sorted = _applySort(products, sortOption);
                return _buildProductsList(context, sorted, ref, sortOption);
              },
              loading: () => _buildLoadingState(),
              error: (error, stackTrace) =>
                  _buildErrorState(context, error.toString()),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildProductsList(
    BuildContext context,
    List<ProductModel> products,
    WidgetRef ref,
    SortOption sortOption,
  ) {
    // Favorites-only filter
    final favoritesOnly = ref.watch(showFavoritesOnlyProvider);
    final favorites = ref.watch(favoritesProvider);
    final visibleProducts = favoritesOnly
        ? products.where((p) => favorites.contains(p.id)).toList()
        : products;

    if (visibleProducts.isEmpty) {
      final favoritesOnly = ref.watch(showFavoritesOnlyProvider);
      if (favoritesOnly) {
        return _buildEmptyFavoritesState(ref);
      }
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (widget.category != null) {
          ref.invalidate(productsByCategoryProvider(widget.category!.id));
        } else {
          ref.invalidate(productsProvider);
        }
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                  Expanded(
                        child: Text(
                      '${visibleProducts.length} products found',
                          style: AppTextStyles.body2.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSizes.paddingS),
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 220),
                          child: TextButton.icon(
                            onPressed: () {
                              _showSortBottomSheet(context);
                            },
                            icon: const Icon(Icons.sort),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _labelForSort(sortOption),
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.paddingM),
                  _buildFilterChips(ref),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                // Taller tiles to fully accommodate content on narrow phones
                childAspectRatio: 0.50,
                crossAxisSpacing: AppSizes.paddingM,
                mainAxisSpacing: AppSizes.paddingM,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => ProductCard(
                  product: visibleProducts[index],
                  onTap: () =>
                      _navigateToProductDetails(context, visibleProducts[index]),
                ),
                childCount: visibleProducts.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSizes.paddingXL)),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: AppSizes.paddingL),
          Text('Loading products...'),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: AppSizes.iconXXL,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSizes.paddingL),
            Text(
              'Oops! Something went wrong',
              style: AppTextStyles.heading3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              error,
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingL),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: AppSizes.iconXXL,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.paddingL),
            Text(
              'No Products Found',
              style: AppTextStyles.heading3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              widget.category != null
                  ? 'No products available in ${widget.category!.name} category.'
                  : 'No products available at the moment.',
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToProductDetails(BuildContext context, ProductModel product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(product: product),
      ),
    );
  }

  Widget _buildFilterChips(WidgetRef ref) {
    final favoritesOnly = ref.watch(showFavoritesOnlyProvider);
    return Wrap(
      spacing: AppSizes.paddingS,
      runSpacing: AppSizes.paddingS,
      children: [
        FilterChip(
          label: const Text('Favorites'),
          selected: favoritesOnly,
          onSelected: (val) {
            ref.read(showFavoritesOnlyProvider.notifier).state = val;
          },
          selectedColor: AppColors.primary.withOpacity(0.15),
          checkmarkColor: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildEmptyFavoritesState(WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: AppSizes.iconXXL,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.paddingL),
            Text(
              'No favorites yet',
              style: AppTextStyles.heading3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              'Tap the heart on a product to add it to favorites.',
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingL),
            OutlinedButton.icon(
              onPressed: () {
                ref.read(showFavoritesOnlyProvider.notifier).state = false;
              },
              icon: const Icon(Icons.list),
              label: const Text('Show All Products'),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToSearch(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const SearchScreen()));
  }

  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusL),
        ),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort Products', style: AppTextStyles.heading3),
            const SizedBox(height: AppSizes.paddingL),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('By Rating'),
              onTap: () {
                Navigator.pop(context);
                ref.read(sortOptionProvider.notifier).state = SortOption.rating;
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('Price: Low to High'),
              onTap: () {
                Navigator.pop(context);
                ref.read(sortOptionProvider.notifier).state = SortOption.priceLowToHigh;
              },
            ),
            ListTile(
              leading: const Icon(Icons.money_off),
              title: const Text('Price: High to Low'),
              onTap: () {
                Navigator.pop(context);
                ref.read(sortOptionProvider.notifier).state = SortOption.priceHighToLow;
              },
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Newest First'),
              onTap: () {
                Navigator.pop(context);
                ref.read(sortOptionProvider.notifier).state = SortOption.newest;
              },
            ),
          ],
        ),
      ),
    );
  }

  String _labelForSort(SortOption option) {
    switch (option) {
      case SortOption.none:
        return 'Sort';
      case SortOption.rating:
        return 'Rating';
      case SortOption.priceLowToHigh:
        return 'Price: Low to High';
      case SortOption.priceHighToLow:
        return 'Price: High to Low';
      case SortOption.newest:
        return 'Newest First';
    }
  }

  List<ProductModel> _applySort(List<ProductModel> products, SortOption option) {
    final list = List<ProductModel>.from(products);
    switch (option) {
      case SortOption.none:
        return list;
      case SortOption.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        return list;
      case SortOption.priceLowToHigh:
        list.sort((a, b) => a.finalPrice.compareTo(b.finalPrice));
        return list;
      case SortOption.priceHighToLow:
        list.sort((a, b) => b.finalPrice.compareTo(a.finalPrice));
        return list;
      case SortOption.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
    }
  }
}
