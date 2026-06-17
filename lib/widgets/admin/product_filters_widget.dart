import 'package:flutter/material.dart';
import '../../constants/app_constants.dart';
import '../../models/category_model.dart';
import '../../services/category_service.dart';

class ProductFiltersWidget extends StatelessWidget {
  final String? selectedCategoryId;
  final String searchQuery;
  final Function(String?) onCategoryChanged;
  final Function(String) onSearchChanged;
  final VoidCallback onClearFilters;
  final TextEditingController searchController;

  const ProductFiltersWidget({
    super.key,
    required this.selectedCategoryId,
    required this.searchQuery,
    required this.onCategoryChanged,
    required this.onSearchChanged,
    required this.onClearFilters,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: AppSizes.paddingS,
                ),
              ),
              onChanged: onSearchChanged,
            ),
          ),
          
          // Category filter
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.paddingL, 
              0, 
              AppSizes.paddingL, 
              AppSizes.paddingM,
            ),
            child: StreamBuilder<List<CategoryModel>>(
              stream: CategoryService().getActiveCategories(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 56,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return SizedBox(
                    height: 56,
                    child: Center(child: Text('Error: ${snapshot.error}')),
                  );
                }
                
                final categories = snapshot.data ?? [];
                
                // Ensure we have categories
                if (categories.isEmpty) {
                  // If no categories are found, we'll add a debug message
                  print('No categories found in the database');
                }
                
                return Row(
                  children: [
                    const Text('Filter by category:'),
                    const SizedBox(width: AppSizes.paddingM),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        value: selectedCategoryId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppSizes.paddingM,
                            vertical: AppSizes.paddingS,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Categories'),
                          ),
                          ...categories.map((category) => DropdownMenuItem<String?>(
                            value: category.id,
                            child: Text(category.name),
                          )),
                        ],
                        onChanged: onCategoryChanged,
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingM),
                    TextButton.icon(
                      onPressed: onClearFilters,
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear'),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
