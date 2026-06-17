import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../services/product_service.dart';
import '../services/order_service.dart';
import '../models/order_model.dart';

// SORTING
enum SortOption { none, rating, priceLowToHigh, priceHighToLow, newest }
final sortOptionProvider = StateProvider<SortOption>((ref) => SortOption.none);

// Favorites-only toggle (UI filter)
final showFavoritesOnlyProvider = StateProvider<bool>((ref) => false);

// CATEGORY PROVIDERS

/// Provider for all categories
final categoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  return ProductService.getCategories();
});

/// Provider for a specific category by ID
final categoryProvider = FutureProvider.family<CategoryModel?, String>((ref, categoryId) {
  return ProductService.getCategoryById(categoryId);
});

// PRODUCT PROVIDERS

/// Provider for all products
final productsProvider = StreamProvider<List<ProductModel>>((ref) {
  return ProductService.getProducts();
});

/// Provider for products by category
final productsByCategoryProvider = StreamProvider.family<List<ProductModel>, String>((ref, categoryId) {
  return ProductService.getProductsByCategory(categoryId);
});

/// Provider for featured products
final featuredProductsProvider = StreamProvider<List<ProductModel>>((ref) {
  return ProductService.getFeaturedProducts();
});

/// Provider for a specific product by ID
final productProvider = FutureProvider.family<ProductModel?, String>((ref, productId) {
  return ProductService.getProductById(productId);
});

/// Provider for similar products
final similarProductsProvider = StreamProvider.family<List<ProductModel>, Map<String, String>>((ref, params) {
  final productId = params['productId']!;
  final categoryId = params['categoryId']!;
  return ProductService.getSimilarProducts(productId, categoryId);
});

// SEARCH PROVIDERS

/// Search query state provider
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Search results provider
final searchResultsProvider = StreamProvider<List<ProductModel>>((ref) {
  final query = ref.watch(searchQueryProvider);
  return ProductService.searchProducts(query);
});

// FILTER PROVIDERS

/// Selected category filter
final selectedCategoryFilterProvider = StateProvider<String?>((ref) => null);

/// Price range filter
final priceRangeFilterProvider = StateProvider<RangeValues?>((ref) => null);

/// Rating filter
final minRatingFilterProvider = StateProvider<double?>((ref) => null);

/// Featured filter
final featuredFilterProvider = StateProvider<bool?>((ref) => null);

/// Tags filter
final tagsFilterProvider = StateProvider<List<String>>((ref) => []);

/// Range values class for price filtering
class RangeValues {
  final double start;
  final double end;
  
  const RangeValues(this.start, this.end);
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RangeValues && other.start == start && other.end == end;
  }
  
  @override
  int get hashCode => start.hashCode ^ end.hashCode;
}

/// Advanced search results with filters
final filteredSearchResultsProvider = StreamProvider<List<ProductModel>>((ref) {
  final query = ref.watch(searchQueryProvider);
  final categoryId = ref.watch(selectedCategoryFilterProvider);
  final priceRange = ref.watch(priceRangeFilterProvider);
  final minRating = ref.watch(minRatingFilterProvider);
  final isFeatured = ref.watch(featuredFilterProvider);
  final tags = ref.watch(tagsFilterProvider);

  return ProductService.searchProductsWithFilters(
    query: query,
    categoryId: categoryId,
    minPrice: priceRange?.start,
    maxPrice: priceRange?.end,
    minRating: minRating,
    isFeatured: isFeatured,
    tags: tags.isEmpty ? null : tags,
  );
});

// UTILITY PROVIDERS

/// Products count by category
final productCountByCategoryProvider = FutureProvider.family<int, String>((ref, categoryId) {
  return ProductService.getProductsCountByCategory(categoryId);
});

/// Check if any filters are active
final hasActiveFiltersProvider = Provider<bool>((ref) {
  final categoryId = ref.watch(selectedCategoryFilterProvider);
  final priceRange = ref.watch(priceRangeFilterProvider);
  final minRating = ref.watch(minRatingFilterProvider);
  final isFeatured = ref.watch(featuredFilterProvider);
  final tags = ref.watch(tagsFilterProvider);

  return categoryId != null ||
      priceRange != null ||
      minRating != null ||
      isFeatured != null ||
      tags.isNotEmpty;
});

/// Clear all filters
final clearFiltersProvider = Provider<void Function()>((ref) {
  return () {
    ref.read(selectedCategoryFilterProvider.notifier).state = null;
    ref.read(priceRangeFilterProvider.notifier).state = null;
    ref.read(minRatingFilterProvider.notifier).state = null;
    ref.read(featuredFilterProvider.notifier).state = null;
    ref.read(tagsFilterProvider.notifier).state = [];
  };
});

// LOADING STATES

/// Loading state for search
final searchLoadingProvider = Provider<bool>((ref) {
  return ref.watch(searchResultsProvider).maybeWhen(
    loading: () => true,
    orElse: () => false,
  );
});

/// Loading state for filtered search
final filteredSearchLoadingProvider = Provider<bool>((ref) {
  return ref.watch(filteredSearchResultsProvider).maybeWhen(
    loading: () => true,
    orElse: () => false,
  );
});

// ORDERS
final userOrdersProvider = StreamProvider.family<List<OrderModel>, String>((ref, userId) {
  return OrderService.getOrders(userId);
});

/// Loading state for categories
final categoriesLoadingProvider = Provider<bool>((ref) {
  return ref.watch(categoriesProvider).maybeWhen(
    loading: () => true,
    orElse: () => false,
  );
});

/// Loading state for products
final productsLoadingProvider = Provider<bool>((ref) {
  return ref.watch(productsProvider).maybeWhen(
    loading: () => true,
    orElse: () => false,
  );
});
