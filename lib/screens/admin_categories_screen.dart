import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../widgets/admin/category_list_widget.dart';

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Categories'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: const CategoryListWidget(),
    );
  }
}
