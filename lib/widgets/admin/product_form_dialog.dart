import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../services/admin_product_service.dart';
import '../../services/category_service.dart';
import '../../utils/validation_utils.dart';
import '../../utils/dialog_utils.dart';
import '../custom_button.dart';

class ProductFormDialog extends StatefulWidget {
  final ProductModel? product;
  final VoidCallback onSuccess;

  const ProductFormDialog({
    super.key,
    this.product,
    required this.onSuccess,
  });

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountPriceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _unitController = TextEditingController();
  final _quantityController = TextEditingController();
  final _stockController = TextEditingController();
  
  final _productService = AdminProductService();
  final _categoryService = CategoryService();
  
  String? _selectedCategoryId;
  String _selectedCategoryName = '';
  bool _isLoading = false;
  bool _isAvailable = true;
  bool _isFeatured = false;
  bool _categoriesLoading = true;
  
  List<CategoryModel> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.product != null) {
      _populateFields();
    }
  }

  Future<void> _loadCategories() async {
    _categoryService.getActiveCategories().listen((categories) {
      if (mounted) {
        setState(() {
          // Filter out any categories with empty IDs and remove duplicates
          _categories = categories
              .where((category) => 
                  category.id.isNotEmpty && 
                  category.name.isNotEmpty)
              .toList();
          
          // Remove duplicates based on ID
          final Map<String, CategoryModel> uniqueCategories = {};
          for (final category in _categories) {
            uniqueCategories[category.id] = category;
          }
          _categories = uniqueCategories.values.toList();
          _categoriesLoading = false;
        });
      }
    });
  }

  void _populateFields() {
    final product = widget.product!;
    _nameController.text = product.name;
    _descriptionController.text = product.description;
    _priceController.text = product.price.toString();
    _discountPriceController.text = product.discountPrice?.toString() ?? '';
    _imageUrlController.text = product.imageUrl;
    _unitController.text = product.unit;
    _quantityController.text = product.quantity.toString();
    _stockController.text = product.stockQuantity.toString();
    _selectedCategoryId = product.categoryId;
    _selectedCategoryName = product.categoryName;
    _isAvailable = product.isAvailable;
    _isFeatured = product.isFeatured;
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;
    
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL, vertical: AppSizes.paddingM),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          maxWidth: 600,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppSizes.radiusM),
                  topRight: Radius.circular(AppSizes.radiusM),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isEditing ? Icons.edit : Icons.add,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSizes.paddingM),
                  Text(
                    isEditing ? 'Edit Product' : 'Add Product',
                    style: AppTextStyles.heading3.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            // Form Content
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: AppSizes.paddingL,
                    right: AppSizes.paddingL,
                    top: AppSizes.paddingL,
                    // Ensure content scrolls above keyboard/safe areas on OnePlus 11
                    bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.paddingL,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Name
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Product Name *',
                          hintText: 'Enter product name',
                          prefixIcon: const Icon(Icons.shopping_bag_outlined, size: 20),
                          filled: true,
                          fillColor: AppColors.background,
                        ),
                        validator: ValidationUtils.validateProductName,
                      ),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      // Category Information (show current category for editing, allow selection for new)
                      if (isEditing) ...[
                        // Show current category as read-only for editing
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSizes.paddingM),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(20),
                            borderRadius: BorderRadius.circular(AppSizes.radiusS),
                            border: Border.all(color: AppColors.primary.withAlpha(50)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(30),
                                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                                ),
                                child: Icon(
                                  Icons.category,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: AppSizes.paddingM),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Category',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _selectedCategoryName.isNotEmpty 
                                          ? _selectedCategoryName 
                                          : 'Unknown Category',
                                      style: AppTextStyles.body1.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        // Show category selection only for new products
                        if (_categoriesLoading) ...[
                          TextFormField(
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Category *',
                              hintText: 'Loading categories...',
                              prefixIcon: const Icon(Icons.category_outlined, size: 20),
                              suffixIcon: const SizedBox(
                                width: 20,
                                height: 20,
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              ),
                              filled: true,
                              fillColor: AppColors.background,
                            ),
                          )
                        ] else ...[
                          DropdownButtonFormField<String>(
                            value: _categories.any((cat) => cat.id == _selectedCategoryId) 
                                ? _selectedCategoryId 
                                : null,
                            decoration: InputDecoration(
                              labelText: 'Category *',
                              prefixIcon: const Icon(Icons.category_outlined, size: 20),
                              filled: true,
                              fillColor: AppColors.background,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              prefixIconConstraints: const BoxConstraints(minWidth: 40),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppSizes.radiusS),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppSizes.radiusS),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppSizes.radiusS),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down),
                            iconSize: 20,
                            items: _categories.isEmpty
                                ? const <DropdownMenuItem<String>>[]
                                : _categories
                                    .where((category) => category.id.isNotEmpty)
                                    .map((category) {
                                  return DropdownMenuItem<String>(
                                    value: category.id,
                                    child: Text(
                                      category.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                            validator: (value) {
                              // Only validate category for new products
                              if (!isEditing) {
                                return ValidationUtils.validateCategory(value);
                              }
                              return null;
                            },
                            onChanged: (value) {
                              setState(() {
                                _selectedCategoryId = value;
                                if (value != null) {
                                  final selectedCategory = _categories
                                      .firstWhere((cat) => cat.id == value);
                                  _selectedCategoryName = selectedCategory.name;
                                }
                              });
                            },
                          ),
                        ],
                      ],
                      const SizedBox(height: AppSizes.paddingM),
                      
                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Description *',
                          hintText: 'Enter product description',
                          prefixIcon: const Icon(Icons.description_outlined, size: 20),
                          filled: true,
                          fillColor: AppColors.background,
                          alignLabelWithHint: true,
                        ),
                        maxLines: 3,
                        validator: ValidationUtils.validateProductDescription,
                      ),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      // Price and Discount Price
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingS),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _priceController,
                                decoration: InputDecoration(
                                  labelText: 'Price (₹) *',
                                  hintText: '0.00',
                                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                                  filled: true,
                                  fillColor: AppColors.background,
                                ),
                                keyboardType: TextInputType.number,
                                validator: ValidationUtils.validatePrice,
                              ),
                            ),
                            const SizedBox(width: AppSizes.paddingM),
                            Expanded(
                              child: TextFormField(
                                controller: _discountPriceController,
                                decoration: InputDecoration(
                                  labelText: 'Discount Price (₹)',
                                  hintText: 'Optional',
                                  prefixIcon: const Icon(Icons.local_offer, size: 20),
                                  filled: true,
                                  fillColor: AppColors.background,
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) => ValidationUtils.validateDiscountPrice(
                                  value, 
                                  _priceController.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      // Unit and Quantity
                      Row(
                        children: [
                            Expanded(
                              child: TextFormField(
                              controller: _unitController,
                              decoration: const InputDecoration(
                                labelText: 'Unit *',
                                hintText: 'kg / pcs / L',
                                isDense: true,
                              ),
                              validator: ValidationUtils.validateUnit,
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingM),
                          Expanded(
                            child: TextFormField(
                              controller: _quantityController,
                              decoration: const InputDecoration(
                                labelText: 'Quantity *',
                                hintText: '1.0',
                                isDense: true,
                              ),
                              keyboardType: TextInputType.number,
                              validator: ValidationUtils.validateQuantity,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      // Stock Quantity
                      TextFormField(
                        controller: _stockController,
                        decoration: const InputDecoration(
                          labelText: 'Stock Quantity *',
                          hintText: 'Number of items in stock',
                        ),
                        keyboardType: TextInputType.number,
                        validator: ValidationUtils.validateStockQuantity,
                      ),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      // Image URL
                      TextFormField(
                        controller: _imageUrlController,
                        decoration: const InputDecoration(
                          labelText: 'Image URL',
                          hintText: 'Enter image URL (optional)',
                        ),
                        validator: ValidationUtils.validateImageUrl,
                      ),
                      const SizedBox(height: AppSizes.paddingM),
                      
                      // Switches
                      SwitchListTile(
                        title: const Text('Available'),
                        subtitle: const Text('Product is available for purchase'),
                        value: _isAvailable,
                        onChanged: (value) => setState(() => _isAvailable = value),
                      ),
                      SwitchListTile(
                        title: const Text('Featured'),
                        subtitle: const Text('Show in featured products'),
                        value: _isFeatured,
                        onChanged: (value) => setState(() => _isFeatured = value),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Action buttons
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppSizes.radiusM),
                  bottomRight: Radius.circular(AppSizes.radiusM),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingL,
                        vertical: AppSizes.paddingM,
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingM),
                  CustomButton(
                    text: isEditing ? 'Update' : 'Add',
                    onPressed: _isLoading ? null : _saveProduct,
                    isLoading: _isLoading,
                    width: 120,
                    height: 48,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    // For new products, ensure category is selected
    final isEditing = widget.product != null;
    if (!isEditing && (_selectedCategoryId == null || _selectedCategoryId!.isEmpty)) {
      DialogUtils.showErrorSnackbar(context, 'Please select a category');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Check if name already exists
      final nameExists = await _productService.productNameExists(
        _nameController.text.trim(),
        excludeId: widget.product?.id,
      );

      if (nameExists) {
        throw Exception('Product name already exists');
      }

      final now = DateTime.now();
      final product = ProductModel(
        id: widget.product?.id ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text),
        discountPrice: _discountPriceController.text.isNotEmpty 
            ? double.parse(_discountPriceController.text) 
            : null,
        imageUrl: _imageUrlController.text.trim(),
        imageUrls: _imageUrlController.text.trim().isNotEmpty 
            ? [_imageUrlController.text.trim()] 
            : [],
        categoryId: _selectedCategoryId!,
        categoryName: _selectedCategoryName,
        unit: _unitController.text.trim(),
        quantity: double.parse(_quantityController.text),
        stockQuantity: int.parse(_stockController.text),
        isAvailable: _isAvailable && int.parse(_stockController.text) > 0,
        isFeatured: _isFeatured,
        rating: widget.product?.rating ?? 0.0,
        reviewCount: widget.product?.reviewCount ?? 0,
        tags: [],
        nutritionInfo: {},
        createdAt: widget.product?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.product != null) {
        await _productService.updateProduct(product);
      } else {
        await _productService.addProduct(product);
      }

      if (mounted) {
        Navigator.of(context).pop();
        DialogUtils.showSuccessSnackbar(
          context,
          'Product ${widget.product != null ? 'updated' : 'added'} successfully',
        );
        widget.onSuccess();
      }
    } catch (e) {
      if (mounted) {
        DialogUtils.showErrorSnackbar(context, 'Error: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _discountPriceController.dispose();
    _imageUrlController.dispose();
    _unitController.dispose();
    _quantityController.dispose();
    _stockController.dispose();
    super.dispose();
  }
}
