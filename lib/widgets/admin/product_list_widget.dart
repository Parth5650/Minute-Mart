import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/product_model.dart';
import '../../services/admin_product_service.dart';
import '../../utils/dialog_utils.dart';
import '../custom_button.dart';
import 'product_card_widget.dart';
import 'product_form_dialog.dart';
import 'product_filters_widget.dart';

class ProductListWidget extends StatefulWidget {
  const ProductListWidget({super.key});

  @override
  State<ProductListWidget> createState() => _ProductListWidgetState();
}

class _ProductListWidgetState extends State<ProductListWidget> {
  final AdminProductService _productService = AdminProductService();
  final TextEditingController _searchController = TextEditingController();
  
  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header section
        Container(
          color: AppColors.surface,
          child: Column(
            children: [
              // Add Product button and toggle filters
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL, vertical: AppSizes.paddingM),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Manage Products',
                            style: AppTextStyles.heading3,
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _showFilters = !_showFilters),
                          icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
                          tooltip: 'Toggle filters',
                          padding: const EdgeInsets.all(AppSizes.paddingS),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.paddingS),
                    SizedBox(
                      width: double.infinity,
                      child: CustomButton(
                        text: 'Add Product',
                        onPressed: () => _showProductDialog(),
                        icon: Icons.add,
                        height: 40,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Filters section
              if (_showFilters)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.paddingM, left: AppSizes.paddingL, right: AppSizes.paddingL),
                  child: ProductFiltersWidget(
                    selectedCategoryId: _selectedCategoryId,
                    searchQuery: _searchQuery,
                    searchController: _searchController,
                    onCategoryChanged: (value) => setState(() => _selectedCategoryId = value),
                    onSearchChanged: (value) => setState(() => _searchQuery = value),
                    onClearFilters: () => setState(() {
                      _selectedCategoryId = null;
                      _searchController.clear();
                      _searchQuery = '';
                    }),
                  ),
                ),
            ],
          ),
        ),

        // Products list
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
              border: Border.all(color: AppColors.divider, width: 1),
            ),
            child: StreamBuilder<List<ProductModel>>(

            stream: _getProductsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return _buildErrorState(snapshot.error.toString());
              }

              final products = _filterProducts(snapshot.data ?? []);

              if (products.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.separated(
                padding: const EdgeInsets.all(AppSizes.paddingL),
                itemCount: products.length,
                separatorBuilder: (context, index) => 
                    const Divider(height: AppSizes.paddingL, thickness: 1),
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ProductCardWidget(
                    product: product,
                    onEdit: () => _showProductDialog(product: product),
                    onDelete: () => _showDeleteDialog(product),
                    onToggleFeatured: () => _toggleProductFeatured(product),
                    onToggleAvailability: () => _toggleProductAvailability(product),
                  );
                },
              );
            },
          ),
        ),
        ),
        const SizedBox(height: AppSizes.paddingM),
      ],
    );
  }

  Stream<List<ProductModel>> _getProductsStream() {
    return _productService.getProducts(categoryId: _selectedCategoryId);
  }

  List<ProductModel> _filterProducts(List<ProductModel> products) {
    if (_searchQuery.isEmpty) return products;
    
    return products.where((product) {
      return product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             product.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             product.categoryName.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 64, color: AppColors.error),
          const SizedBox(height: AppSizes.paddingL),
          Text('Error: $error', style: AppTextStyles.body1),
          const SizedBox(height: AppSizes.paddingL),
          CustomButton(
            text: 'Retry',
            onPressed: () => setState(() {}),
            width: 120,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.inventory_outlined,
            size: 80,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSizes.paddingL),
          Text(
            _searchQuery.isNotEmpty || _selectedCategoryId != null
                ? 'No Products Found'
                : 'No Products Yet',
            style: AppTextStyles.heading3.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            _searchQuery.isNotEmpty || _selectedCategoryId != null
                ? 'Try adjusting your search or filters'
                : 'Add your first product to get started',
            style: AppTextStyles.body2,
          ),
          const SizedBox(height: AppSizes.paddingL),
          CustomButton(
            text: _searchQuery.isNotEmpty || _selectedCategoryId != null
                ? 'Clear Filters'
                : 'Add First Product',
            onPressed: () {
              if (_searchQuery.isNotEmpty || _selectedCategoryId != null) {
                setState(() {
                  _selectedCategoryId = null;
                  _searchController.clear();
                  _searchQuery = '';
                });
              } else {
                _showProductDialog();
              }
            },
            icon: _searchQuery.isNotEmpty || _selectedCategoryId != null
                ? Icons.clear
                : Icons.add,
            width: 200,
          ),
        ],
      ),
    );
  }

  void _showProductDialog({ProductModel? product}) {
    showDialog(
      context: context,
      builder: (context) => ProductFormDialog(
        product: product,
        onSuccess: () {}, // Refresh happens automatically via stream
      ),
    );
  }

  Future<void> _toggleProductFeatured(ProductModel product) async {
    try {
      await _productService.toggleProductFeatured(
        product.id,
        !product.isFeatured,
      );
      
      if (mounted) {
        DialogUtils.showSuccessSnackbar(
          context,
          'Product ${!product.isFeatured ? 'featured' : 'unfeatured'} successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showErrorSnackbar(context, 'Error: $e');
      }
    }
  }

  Future<void> _toggleProductAvailability(ProductModel product) async {
    try {
      await _productService.toggleProductAvailability(
        product.id,
        !product.isAvailable,
      );
      
      if (mounted) {
        DialogUtils.showSuccessSnackbar(
          context,
          'Product ${!product.isAvailable ? 'enabled' : 'disabled'} successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showErrorSnackbar(context, 'Error: $e');
      }
    }
  }

  void _showDeleteDialog(ProductModel product) {
    DialogUtils.showConfirmDialog(
      context: context,
      title: 'Delete Product',
      message: 'Are you sure you want to delete "${product.name}"?',
      confirmText: 'Delete',
      onConfirm: () => _deleteProduct(product),
    );
  }

  Future<void> _deleteProduct(ProductModel product) async {
    try {
      await _productService.deleteProduct(product.id);
      
      if (mounted) {
        DialogUtils.showSuccessSnackbar(
          context,
          'Product deleted successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showErrorSnackbar(context, 'Error: $e');
      }
    }
  }
}
