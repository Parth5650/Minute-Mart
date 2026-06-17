import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_button.dart';
import 'categories_screen.dart';
import 'search_screen.dart';
import 'products_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_products_screen.dart';
import 'login_screen.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';
import '../utils/sample_data.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isAdmin = ref.watch(isAdminProvider);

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
                Icons.shopping_basket,
                size: AppSizes.iconS,
                color: AppColors.surface,
              ),
            ),
            const SizedBox(width: AppSizes.paddingS),
            Text(
              AppStrings.appName,
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        actions: [
          // Cart icon for logged-in users
          if (user != null)
            Consumer(builder: (context, ref, _) {
              final cartItemsAsync = ref.watch(cartItemsProvider);
              final count = cartItemsAsync.maybeWhen(
                data: (items) => items.fold<int>(0, (sum, it) => sum + it.quantity),
                orElse: () => 0,
              );
              return IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                tooltip: 'Cart',
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.shopping_cart_outlined),
                    if (count > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(minWidth: 18),
                          child: Text(
                            count > 99 ? '99+' : '$count',
                            style: AppTextStyles.caption.copyWith(color: AppColors.surface, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          IconButton(
            onPressed: () => _navigateToSearch(context),
            icon: const Icon(Icons.search),
            tooltip: 'Search products',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'logout') {
                _showLogoutDialog(context, ref);
              } else if (value == 'seed') {
                _seedData(context);
              }
            },
            itemBuilder: (context) => [
              if (isAdmin) const PopupMenuItem(
                value: 'seed',
                child: Row(
                  children: [
                    Icon(Icons.cloud_download_outlined, color: AppColors.textSecondary),
                    SizedBox(width: AppSizes.paddingS),
                    Text('Seed Sample Data'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: AppColors.textSecondary),
                    SizedBox(width: AppSizes.paddingS),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.paddingL),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAdmin ? 'Admin Dashboard' : 'Welcome back!',
                      style: AppTextStyles.heading3.copyWith(
                        color: AppColors.surface,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingS),
                    Text(
                      user?.fullName ?? 'User',
                      style: AppTextStyles.body1.copyWith(
                        color: AppColors.surface.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingS),
                    Text(
                      isAdmin 
                          ? 'Manage your store inventory and products' 
                          : AppStrings.quickDelivery,
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.surface.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSizes.paddingXXL),

              // Quick actions section
              Text(
                isAdmin ? 'Admin Actions' : 'Quick Actions',
                style: AppTextStyles.heading3,
              ),
              const SizedBox(height: AppSizes.paddingL),

              // Browse Categories button
              CustomButton(
                text: 'Browse Categories',
                onPressed: () => _navigateToCategories(context),
                icon: Icons.category_outlined,
              ),
              
              const SizedBox(height: AppSizes.paddingM),
              
              // Browse All Products button
              CustomButton(
                text: 'All Products',
                onPressed: () => _navigateToAllProducts(context),
                icon: Icons.shopping_basket_outlined,
              ),
              
              const SizedBox(height: AppSizes.paddingM),
              
              // Search Products button
              CustomButton(
                text: 'Search Products',
                onPressed: () => _navigateToSearch(context),
                icon: Icons.search_outlined,
              ),
              
              const SizedBox(height: AppSizes.paddingM),
              
              // Admin-only actions
              if (isAdmin) ...[
                // Manage Products button (admin only)
                CustomButton(
                  text: 'Manage Products',
                  onPressed: () => _navigateToManageProducts(context),
                  icon: Icons.inventory_outlined,
                ),
                
                const SizedBox(height: AppSizes.paddingM),
                
                // Manage Categories button (admin only)
                CustomButton(
                  text: 'Manage Categories',
                  onPressed: () => _navigateToManageCategories(context),
                  icon: Icons.category_outlined,
                ),
              ],

              const SizedBox(height: AppSizes.paddingL),

              const SizedBox(height: AppSizes.paddingXXL),

              // Features section
              Text(
                'Features',
                style: AppTextStyles.heading3,
              ),
              const SizedBox(height: AppSizes.paddingL),

              _buildFeatureCard(
                icon: Icons.local_shipping,
                title: 'Quick Delivery',
                description: 'Get your groceries delivered in minutes',
                color: AppColors.primary,
              ),

              const SizedBox(height: AppSizes.paddingM),

              _buildFeatureCard(
                icon: Icons.eco,
                title: 'Fresh Products',
                description: 'Quality groceries sourced from local markets',
                color: AppColors.secondary,
              ),

              const SizedBox(height: AppSizes.paddingM),

              _buildFeatureCard(
                icon: Icons.payment,
                title: 'Easy Payment',
                description: 'Multiple payment options for your convenience',
                color: AppColors.primaryLight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: AppColors.divider,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            child: Icon(
              icon,
              color: color,
              size: AppSizes.iconM,
            ),
          ),
          const SizedBox(width: AppSizes.paddingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingXS),
                Text(
                  description,
                  style: AppTextStyles.body2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await ref.read(authProvider.notifier).signOut();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                }
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error logging out: $error'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }


  void _navigateToCategories(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CategoriesScreen(),
      ),
    );
  }

  void _navigateToAllProducts(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ProductsScreen(
          title: 'All Products',
        ),
      ),
    );
  }

  void _navigateToSearch(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SearchScreen(),
      ),
    );
  }


  void _navigateToManageProducts(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AdminProductsScreen(),
      ),
    );
  }

  void _navigateToManageCategories(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AdminCategoriesScreen(),
      ),
    );
  }

  Future<void> _seedData(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Seeding sample data...')),
    );
    try {
      await SampleDataSeeder.seedDatabase();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sample data added successfully')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to seed: $e')),
        );
      }
    }
  }
}
