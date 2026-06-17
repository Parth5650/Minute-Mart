import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../providers/product_provider.dart';
import '../models/product_model.dart';
import '../widgets/product_card.dart';
import 'product_details_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-focus the search field when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    // Clear search query when leaving the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchQueryProvider.notifier).state = '';
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(searchResultsProvider);
    final hasActiveFilters = ref.watch(hasActiveFiltersProvider);
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Search Products'),
        actions: [
          if (hasActiveFilters)
            IconButton(
              onPressed: () {
                ref.read(clearFiltersProvider)();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Filters cleared')),
                );
              },
              icon: const Icon(Icons.clear_all),
              tooltip: 'Clear filters',
            ),
          IconButton(
            onPressed: () => _showFiltersBottomSheet(context),
            icon: Stack(
              children: [
                const Icon(Icons.filter_list),
                if (hasActiveFilters)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            tooltip: 'Filters',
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
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: 'Search for products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          ref.read(searchQueryProvider.notifier).state = '';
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
                ref.read(searchQueryProvider.notifier).state = value.trim();
                setState(() {});
              },
            ),
          ),

          // Active Filters Display
          if (hasActiveFilters)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
              color: AppColors.surface,
              child: _buildActiveFilters(),
            ),

          // Search Results
          Expanded(
            child: searchQuery.isEmpty
                ? _buildSearchSuggestions()
                : searchResults.when(
                    data: (products) => _buildSearchResults(context, products),
                    loading: () => _buildLoadingState(),
                    error: (error, stackTrace) => _buildErrorState(error.toString()),
                  ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildSearchSuggestions() {
    final categoriesAsync = ref.watch(categoriesProvider);
    final featuredProducts = ref.watch(featuredProductsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Search Suggestions',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: AppSizes.paddingL),
          
          // Popular Categories
          Text(
            'Popular Categories',
            style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSizes.paddingM),
          categoriesAsync.when(
            data: (categories) => Wrap(
              spacing: AppSizes.paddingS,
              runSpacing: AppSizes.paddingS,
              children: categories.take(6).map((category) => ActionChip(
                label: Text(category.name),
                onPressed: () {
                  _searchController.text = category.name;
                  ref.read(searchQueryProvider.notifier).state = category.name;
                  ref.read(selectedCategoryFilterProvider.notifier).state = category.id;
                },
              )).toList(),
            ),
            loading: () => const CircularProgressIndicator(),
            error: (_, __) => const SizedBox(),
          ),
          
          const SizedBox(height: AppSizes.paddingXL),
          
          // Featured Products
          Text(
            'Featured Products',
            style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSizes.paddingM),
          featuredProducts.when(
            data: (products) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.50,
                crossAxisSpacing: AppSizes.paddingM,
                mainAxisSpacing: AppSizes.paddingM,
              ),
              itemCount: products.take(4).length,
              itemBuilder: (context, index) => ProductCard(
                product: products[index],
                onTap: () => _navigateToProductDetails(context, products[index]),
              ),
            ),
            loading: () => const CircularProgressIndicator(),
            error: (_, __) => const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, List<ProductModel> products) {
    if (products.isEmpty) {
      return _buildNoResultsState();
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            child: Text(
              '${products.length} results found',
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.56,
              crossAxisSpacing: AppSizes.paddingM,
              mainAxisSpacing: AppSizes.paddingM,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => ProductCard(
                product: products[index],
                onTap: () => _navigateToProductDetails(context, products[index]),
              ),
              childCount: products.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: AppSizes.paddingXL),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: AppSizes.paddingL),
          Text(
            'Searching products...',
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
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
              'Search Error',
              style: AppTextStyles.heading3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              error,
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: AppSizes.iconXXL,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSizes.paddingL),
            Text(
              'No Results Found',
              style: AppTextStyles.heading3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              'Try different keywords or adjust your filters',
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingL),
            ElevatedButton(
              onPressed: () {
                _searchController.clear();
                ref.read(searchQueryProvider.notifier).state = '';
                ref.read(clearFiltersProvider)();
              },
              child: const Text('Clear Search'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveFilters() {
    final selectedCategory = ref.watch(selectedCategoryFilterProvider);
    final priceRange = ref.watch(priceRangeFilterProvider);
    final minRating = ref.watch(minRatingFilterProvider);
    final isFeatured = ref.watch(featuredFilterProvider);

    List<Widget> filterChips = [];

    if (selectedCategory != null) {
      filterChips.add(
        Chip(
          label: const Text('Category'),
          onDeleted: () {
            ref.read(selectedCategoryFilterProvider.notifier).state = null;
          },
        ),
      );
    }

    if (priceRange != null) {
      filterChips.add(
        Chip(
          label: Text('₹${priceRange.start.toInt()} - ₹${priceRange.end.toInt()}'),
          onDeleted: () {
            ref.read(priceRangeFilterProvider.notifier).state = null;
          },
        ),
      );
    }

    if (minRating != null) {
      filterChips.add(
        Chip(
          label: Text('Rating ${minRating.toStringAsFixed(1)}+'),
          onDeleted: () {
            ref.read(minRatingFilterProvider.notifier).state = null;
          },
        ),
      );
    }

    if (isFeatured == true) {
      filterChips.add(
        Chip(
          label: const Text('Featured'),
          onDeleted: () {
            ref.read(featuredFilterProvider.notifier).state = null;
          },
        ),
      );
    }

    if (filterChips.isEmpty) return const SizedBox();

    return Container(
      padding: const EdgeInsets.only(bottom: AppSizes.paddingM),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filterChips
              .map((chip) => Padding(
                    padding: const EdgeInsets.only(right: AppSizes.paddingS),
                    child: chip,
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showFiltersBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusL),
        ),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Products',
                    style: AppTextStyles.heading3,
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(clearFiltersProvider)();
                    },
                    child: const Text('Clear All'),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingL),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    // Categories Filter
                    Text(
                      'Category',
                      style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    // Add category selection here
                    
                    const SizedBox(height: AppSizes.paddingL),
                    
                    // Rating Filter
                    Text(
                      'Minimum Rating',
                      style: AppTextStyles.body1.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    // Add rating slider here
                    
                    const SizedBox(height: AppSizes.paddingL),
                    
                    // Featured Filter
                    SwitchListTile(
                      title: const Text('Featured Products Only'),
                      value: ref.watch(featuredFilterProvider) ?? false,
                      onChanged: (value) {
                        ref.read(featuredFilterProvider.notifier).state = value ? true : null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.paddingL),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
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
}
