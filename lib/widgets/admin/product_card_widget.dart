import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/product_model.dart';

class ProductCardWidget extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleFeatured;
  final VoidCallback onToggleAvailability;

  const ProductCardWidget({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleFeatured,
    required this.onToggleAvailability,
  });

  @override
  Widget build(BuildContext context) {
    // If no image URL is stored, generate a name-based fallback image
    final String displayImageUrl = product.imageUrl.isNotEmpty
        ? product.imageUrl
        : 'https://source.unsplash.com/800x800/?${Uri.encodeComponent(product.name)}';

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: product.isAvailable
              ? AppColors.divider
              : AppColors.error.withAlpha(100),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  border: Border.all(color: AppColors.divider, width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  child: Image.network(
                    displayImageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(
                          Icons.inventory,
                          color: AppColors.primary,
                        ),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSizes.paddingXS),
                    Text(
                      product.categoryName,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSizes.paddingS),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Price',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: AppSizes.paddingS,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    product.formattedPrice,
                                    style: AppTextStyles.body1.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  if (product.hasDiscount)
                                    Text(
                                      product.formattedOriginalPrice,
                                      style: AppTextStyles.body2.copyWith(
                                        decoration: TextDecoration.lineThrough,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSizes.paddingM),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Stock',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${product.stockQuantity} units',
                              style: AppTextStyles.body2.copyWith(
                                color: product.stockQuantity <= 10
                                    ? AppColors.error
                                    : AppColors.textPrimary,
                                fontWeight: product.stockQuantity <= 10
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                            if (product.stockQuantity <= 10)
                              Text(
                                'Low stock',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (product.description.isNotEmpty) ...[
            const SizedBox(height: AppSizes.paddingS),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSizes.paddingS),
              decoration: BoxDecoration(
                color: AppColors.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Text(
                product.description,
                style: AppTextStyles.body2.copyWith(
                  color: AppColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],

          const SizedBox(height: AppSizes.paddingM),
          // Action buttons
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            alignment: WrapAlignment.start,
            children: [
              // Toggle featured
              _buildActionButton(
                onPressed: onToggleFeatured,
                icon: product.isFeatured ? Icons.star : Icons.star_outline,
                label: product.isFeatured ? 'Unfeature' : 'Feature',
                color: AppColors.secondary,
              ),
              // Toggle availability
              _buildActionButton(
                onPressed: onToggleAvailability,
                icon: product.isAvailable ? Icons.pause : Icons.play_arrow,
                label: product.isAvailable ? 'Disable' : 'Enable',
                color: product.isAvailable
                    ? AppColors.error
                    : AppColors.primary,
              ),
              // Edit button
              _buildActionButton(
                onPressed: onEdit,
                icon: Icons.edit,
                label: 'Edit',
                color: AppColors.primary,
              ),
              // Delete button
              _buildActionButton(
                onPressed: onDelete,
                icon: Icons.delete,
                label: 'Delete',
                color: AppColors.error,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: TextButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        style: TextButton.styleFrom(
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}
