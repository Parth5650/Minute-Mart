import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/category_model.dart';
import '../../services/category_service.dart';
import '../../utils/validation_utils.dart';
import '../../utils/dialog_utils.dart';
import '../custom_button.dart';

class CategoryFormDialog extends StatefulWidget {
  final CategoryModel? category;
  final VoidCallback onSuccess;

  const CategoryFormDialog({
    super.key,
    this.category,
    required this.onSuccess,
  });

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _categoryService = CategoryService();
  
  bool _isLoading = false;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final category = widget.category!;
    _nameController.text = category.name;
    _descriptionController.text = category.description;
    _imageUrlController.text = category.imageUrl;
    _isActive = category.isActive;
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.category != null;

    return Dialog(
      insetPadding: const EdgeInsets.all(AppSizes.paddingL),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 500,
          // Limit height and allow internal scrolling to prevent overflow
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Container(
          width: double.infinity,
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
                    isEditing ? 'Edit Category' : 'Add Category',
                    style: AppTextStyles.heading3.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            // Form Content (scrollable)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingL),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Category Name',
                hintText: 'Enter category name',
              ),
              validator: ValidationUtils.validateCategoryName,
            ),
            const SizedBox(height: AppSizes.paddingM),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Enter category description',
              ),
              maxLines: 3,
              validator: ValidationUtils.validateCategoryDescription,
            ),
            const SizedBox(height: AppSizes.paddingM),
            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                labelText: 'Image URL (optional)',
                hintText: 'Enter image URL',
              ),
              validator: ValidationUtils.validateImageUrl,
            ),
            const SizedBox(height: AppSizes.paddingM),
                    SwitchListTile(
                      title: const Text('Active'),
                      subtitle: const Text('Category will be visible to users'),
                      value: _isActive,
                      onChanged: (value) => setState(() => _isActive = value),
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
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSizes.paddingM,
                runSpacing: AppSizes.paddingS,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingM,
                        vertical: AppSizes.paddingS,
                      ),
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: Text(
                      'Cancel',
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  CustomButton(
                    text: isEditing ? 'Update' : 'Add',
                    onPressed: _isLoading ? null : _saveCategory,
                    isLoading: _isLoading,
                    width: 120,
                    height: 44,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Future<void> _saveCategory() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Check if name already exists
      final nameExists = await _categoryService.categoryNameExists(
        _nameController.text.trim(),
        excludeId: widget.category?.id,
      );

      if (nameExists) {
        throw Exception('Category name already exists');
      }

      final now = DateTime.now();
      final category = CategoryModel(
        id: widget.category?.id ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
        order: widget.category?.order ?? await _categoryService.getNextOrderNumber(),
        isActive: _isActive,
        createdAt: widget.category?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.category != null) {
        await _categoryService.updateCategory(category);
      } else {
        await _categoryService.addCategory(category);
      }

      if (mounted) {
        Navigator.of(context).pop();
        DialogUtils.showSuccessSnackbar(
          context,
          'Category ${widget.category != null ? 'updated' : 'added'} successfully',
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
    _imageUrlController.dispose();
    super.dispose();
  }
}
