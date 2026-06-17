class ValidationUtils {
  // Category validation
  static String? validateCategoryName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter category name';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  static String? validateCategoryDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter description';
    }
    return null;
  }

  // Product validation
  static String? validateProductName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter product name';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  static String? validateProductDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter description';
    }
    return null;
  }

  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter price';
    }
    final price = double.tryParse(value.trim());
    if (price == null || price <= 0) {
      return 'Please enter valid price';
    }
    return null;
  }

  static String? validateDiscountPrice(String? value, String? originalPrice) {
    if (value != null && value.trim().isNotEmpty) {
      final discount = double.tryParse(value.trim());
      if (discount == null || discount <= 0) {
        return 'Invalid discount price';
      }
      if (originalPrice != null) {
        final price = double.tryParse(originalPrice.trim());
        if (price != null && discount >= price) {
          return 'Must be less than price';
        }
      }
    }
    return null;
  }

  static String? validateUnit(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter unit';
    }
    return null;
  }

  static String? validateQuantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter quantity';
    }
    final quantity = double.tryParse(value.trim());
    if (quantity == null || quantity <= 0) {
      return 'Invalid quantity';
    }
    return null;
  }

  static String? validateStockQuantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter stock quantity';
    }
    final stock = int.tryParse(value.trim());
    if (stock == null || stock < 0) {
      return 'Please enter valid stock quantity';
    }
    return null;
  }

  static String? validateCategory(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please select a category';
    }
    return null;
  }

  // URL validation
  static String? validateImageUrl(String? value) {
    if (value != null && value.trim().isNotEmpty) {
      final uri = Uri.tryParse(value.trim());
      if (uri?.hasAbsolutePath != true) {
        return 'Please enter a valid URL';
      }
    }
    return null;
  }
}
