import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../widgets/admin/product_list_widget.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: const ProductListWidget(),
    );
  }
}
