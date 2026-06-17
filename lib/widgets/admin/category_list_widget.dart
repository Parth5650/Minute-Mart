import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/category_model.dart';
import '../../services/category_service.dart';
import '../../services/admin_product_service.dart';
import '../../utils/dialog_utils.dart';
import '../custom_button.dart';
import 'category_card_widget.dart';
import 'category_form_dialog.dart';

class CategoryListWidget extends StatefulWidget {
  const CategoryListWidget({super.key});

  @override
  State<CategoryListWidget> createState() => _CategoryListWidgetState();
}

class _CategoryListWidgetState extends State<CategoryListWidget> {
  final CategoryService _categoryService = CategoryService();
  final AdminProductService _productService = AdminProductService();
  Map<String, int> _productCounts = {};

  @override
  void initState() {
    super.initState();
    _loadProductCounts();
  }

  Future<void> _loadProductCounts() async {
    final counts = await _productService.getProductsCountByCategory();
    if (mounted) {
      setState(() {
        _productCounts = counts;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CategoryModel>>(
      stream: _categoryService.getCategories(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

          if (snapshot.hasError) {
            final error = snapshot.error.toString();
            if (error.contains('index') || error.contains('composite')) {
              return _buildIndexErrorState();
            }
            return _buildErrorState(error);
          }

        final categories = snapshot.data ?? [];

        return Column(
          children: [
            // Header with Add Category button
            Padding(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manage Categories',
                    style: AppTextStyles.heading2,
                  ),
                  const SizedBox(height: AppSizes.paddingL),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showCategoryDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Category'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.surface,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Categories list
            Expanded(
              child: categories.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSizes.paddingL),
                      itemCount: categories.length,
                      separatorBuilder: (context, index) => 
                          const SizedBox(height: AppSizes.paddingM),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final productCount = _productCounts[category.id] ?? 0;
                        return CategoryCardWidget(
                          category: category,
                          productCount: productCount,
                          onEdit: () => _showCategoryDialog(category: category),
                          onDelete: () => _showDeleteDialog(category, productCount),
                          onToggleStatus: () => _toggleCategoryStatus(category),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildIndexErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.warning, size: 64, color: AppColors.error),
          const SizedBox(height: AppSizes.paddingL),
          Text(
            'Database Index Required',
            style: AppTextStyles.heading3.copyWith(color: AppColors.error),
          ),
          const SizedBox(height: AppSizes.paddingM),
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
            decoration: BoxDecoration(
              color: AppColors.error.withAlpha(20),
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            child: Column(
              children: [
                Text(
                  'Firebase requires database indexes for complex queries.',
                  style: AppTextStyles.body2,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.paddingS),
                Text(
                  'The app should work after a few moments as we\'ve simplified the queries.',
                  style: AppTextStyles.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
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
            Icons.category_outlined,
            size: 80,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSizes.paddingL),
          Text(
            'No Categories Yet',
            style: AppTextStyles.heading3.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            'Add your first category to get started',
            style: AppTextStyles.body2,
          ),
          const SizedBox(height: AppSizes.paddingL),
          CustomButton(
            text: 'Add First Category',
            onPressed: () => _showCategoryDialog(),
            icon: Icons.add,
            width: 200,
          ),
        ],
      ),
    );
  }

  void _showCategoryDialog({CategoryModel? category}) {
    showDialog(
      context: context,
      builder: (context) => CategoryFormDialog(
        category: category,
        onSuccess: () => _loadProductCounts(),
      ),
    );
  }

  Future<void> _toggleCategoryStatus(CategoryModel category) async {
    try {
      await _categoryService.toggleCategoryStatus(
        category.id,
        !category.isActive,
      );
      
      if (mounted) {
        DialogUtils.showSuccessSnackbar(
          context,
          'Category ${!category.isActive ? 'activated' : 'deactivated'} successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showErrorSnackbar(context, 'Error: $e');
      }
    }
  }

  void _showDeleteDialog(CategoryModel category, int productCount) {
    DialogUtils.showConfirmDialog(
      context: context,
      title: 'Delete Category',
      message: 'Are you sure you want to delete "${category.name}"?',
      confirmText: 'Delete',
      onConfirm: productCount == 0 ? () => _deleteCategory(category) : () {},
      warningWidget: productCount > 0 
          ? DialogUtils.buildWarningWidget(
              'This category has $productCount products. You need to remove or reassign them first.',
            )
          : null,
    );
  }

  Future<void> _deleteCategory(CategoryModel category) async {
    try {
      await _categoryService.deleteCategory(category.id);
      
      if (mounted) {
        DialogUtils.showSuccessSnackbar(
          context,
          'Category deleted successfully',
        );
        _loadProductCounts();
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showErrorSnackbar(context, 'Error: $e');
      }
    }
  }
}
