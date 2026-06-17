import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class SampleDataSeeder {
  static Future<void> seedDatabase() async {
    try {
      // Clear existing data (optional)
      await _clearExistingData();
      
      // Add categories
      await _addCategories();
      
      // Add products
      await _addProducts();
      
      print('✅ Sample data added successfully!');
    } catch (e) {
      print('❌ Error adding sample data: $e');
      rethrow;
    }
  }

  static Future<void> _clearExistingData() async {
    // Optional: Clear existing data
    // Be careful with this in production!
    final productsSnapshot = await FirebaseFirestore.instance.collection('products').get();
    for (var doc in productsSnapshot.docs) {
      await doc.reference.delete();
    }
    
    final categoriesSnapshot = await FirebaseFirestore.instance.collection('categories').get();
    for (var doc in categoriesSnapshot.docs) {
      await doc.reference.delete();
    }
    
    print('🧹 Cleared existing data');
  }

  static Future<void> _addCategories() async {
    final categories = [
      CategoryModel(
        id: 'groceries',
        name: 'Groceries & Kitchen',
        description: 'Rice, atta, pulses, oil, sugar, salt and more',
        imageUrl: 'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=400&h=300&fit=crop',
        order: 0,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'fruits',
        name: 'Fruits',
        description: 'Fresh fruits and seasonal produce',
        imageUrl: 'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?w=400&h=300&fit=crop',
        order: 1,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'vegetables',
        name: 'Vegetables',
        description: 'Fresh vegetables and leafy greens',
        imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400&h=300&fit=crop',
        order: 2,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'dairy',
        name: 'Dairy',
        description: 'Milk, cheese, yogurt and dairy products',
        imageUrl: 'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=400&h=300&fit=crop',
        order: 3,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'bakery',
        name: 'Bakery',
        description: 'Fresh bread, cakes and baked goods',
        imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400&h=300&fit=crop',
        order: 4,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'snacks_beverages',
        name: 'Snacks & Beverages',
        description: 'Chips, namkeen, chocolates, drinks, tea & coffee',
        imageUrl: 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?w=400&h=300&fit=crop',
        order: 5,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'personal_care',
        name: 'Personal Care & Hygiene',
        description: 'Soap, shampoo, toothpaste, sanitizer, diapers and more',
        imageUrl: 'https://images.unsplash.com/photo-1598440947619-2c35fc9aa3e1?w=400&h=300&fit=crop',
        order: 6,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    for (var category in categories) {
      await ProductService.addCategory(category);
    }
    
    print('📁 Added ${categories.length} categories');
  }

  static Future<void> _addProducts() async {
    final products = [
      // Groceries & Kitchen Essentials
      ProductModel(
        id: 'rice-5kg',
        name: 'Rice (5 kg)',
        description: 'Premium quality raw rice for daily cooking.',
        price: 320.0,
        imageUrl: 'https://images.unsplash.com/photo-1560807707-8cc77767d783?w=400&h=400&fit=crop',
        imageUrls: [],
        categoryId: 'groceries',
        categoryName: 'Groceries & Kitchen',
        unit: 'bag',
        quantity: 5.0,
        stockQuantity: 40,
        isAvailable: true,
        isFeatured: false,
        rating: 4.2,
        reviewCount: 12,
        tags: ['rice','groceries'],
        nutritionInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'atta-5kg',
        name: 'Wheat Flour (Atta) 5 kg',
        description: 'Chakki fresh whole wheat flour.',
        price: 260.0,
        imageUrl: 'https://images.unsplash.com/photo-1604503468506-593b34d5cf8d?w=400&h=400&fit=crop',
        imageUrls: [],
        categoryId: 'groceries',
        categoryName: 'Groceries & Kitchen',
        unit: 'bag',
        quantity: 5.0,
        stockQuantity: 50,
        isAvailable: true,
        isFeatured: false,
        rating: 4.3,
        reviewCount: 18,
        tags: ['atta','groceries'],
        nutritionInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'pulses-1kg',
        name: 'Toor Dal (1 kg)',
        description: 'High-quality toor dal rich in protein.',
        price: 160.0,
        imageUrl: 'https://images.unsplash.com/photo-1626607003718-0b0be5d810e9?w=400&h=400&fit=crop',
        imageUrls: [],
        categoryId: 'groceries',
        categoryName: 'Groceries & Kitchen',
        unit: 'kg',
        quantity: 1.0,
        stockQuantity: 70,
        isAvailable: true,
        isFeatured: false,
        rating: 4.4,
        reviewCount: 22,
        tags: ['dal','protein'],
        nutritionInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'oil-1l',
        name: 'Refined Oil (1 L)',
        description: 'Light refined cooking oil for everyday use.',
        price: 140.0,
        imageUrl: 'https://images.unsplash.com/photo-1469155472021-fb22c3b1a173?w=400&h=400&fit=crop',
        imageUrls: [],
        categoryId: 'groceries',
        categoryName: 'Groceries & Kitchen',
        unit: 'liter',
        quantity: 1.0,
        stockQuantity: 80,
        isAvailable: true,
        isFeatured: false,
        rating: 4.1,
        reviewCount: 9,
        tags: ['oil'],
        nutritionInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      // Fruits
      ProductModel(
        id: 'apple-red',
        name: 'Red Apple',
        description: 'Fresh red apples, sweet and crunchy. Perfect for snacking or baking.',
        price: 120.0,
        discountPrice: 99.0,
        imageUrl: 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=400&h=400&fit=crop',
        imageUrls: ['https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=400&h=400&fit=crop'],
        categoryId: 'fruits',
        categoryName: 'Fruits',
        unit: 'kg',
        quantity: 1.0,
        stockQuantity: 50,
        isAvailable: true,
        isFeatured: true,
        rating: 4.5,
        reviewCount: 23,
        tags: ['apple', 'fruit', 'fresh', 'organic'],
        nutritionInfo: {'Calories': '52', 'Carbs': '14g', 'Fiber': '2.4g', 'Vitamin C': '4.6mg'},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'banana',
        name: 'Banana',
        description: 'Ripe yellow bananas, perfect for snacking or smoothies.',
        price: 60.0,
        imageUrl: 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400&h=400&fit=crop',
        imageUrls: ['https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400&h=400&fit=crop'],
        categoryId: 'fruits',
        categoryName: 'Fruits',
        unit: 'dozen',
        quantity: 1.0,
        stockQuantity: 30,
        isAvailable: true,
        isFeatured: false,
        rating: 4.2,
        reviewCount: 15,
        tags: ['banana', 'fruit', 'potassium', 'energy'],
        nutritionInfo: {'Calories': '89', 'Carbs': '23g', 'Potassium': '358mg'},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'orange',
        name: 'Orange',
        description: 'Juicy oranges packed with vitamin C. Great for fresh juice.',
        price: 80.0,
        discountPrice: 70.0,
        imageUrl: 'https://images.unsplash.com/photo-1582979512210-99b6a53386f9?w=400&h=400&fit=crop',
        imageUrls: ['https://images.unsplash.com/photo-1582979512210-99b6a53386f9?w=400&h=400&fit=crop'],
        categoryId: 'fruits',
        categoryName: 'Fruits',
        unit: 'kg',
        quantity: 1.0,
        stockQuantity: 40,
        isAvailable: true,
        isFeatured: true,
        rating: 4.7,
        reviewCount: 31,
        tags: ['orange', 'citrus', 'vitamin-c', 'juice'],
        nutritionInfo: {'Calories': '47', 'Vitamin C': '53mg', 'Fiber': '2.4g'},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      
      // Vegetables
      ProductModel(
        id: 'tomato',
        name: 'Fresh Tomato',
        description: 'Fresh red tomatoes, perfect for cooking and salads.',
        price: 40.0,
        imageUrl: 'https://images.unsplash.com/photo-1546470427-e26264be0b10?w=400&h=400&fit=crop',
        imageUrls: ['https://images.unsplash.com/photo-1546470427-e26264be0b10?w=400&h=400&fit=crop'],
        categoryId: 'vegetables',
        categoryName: 'Vegetables',
        unit: 'kg',
        quantity: 1.0,
        stockQuantity: 25,
        isAvailable: true,
        isFeatured: false,
        rating: 4.3,
        reviewCount: 18,
        tags: ['tomato', 'vegetable', 'cooking', 'salad'],
        nutritionInfo: {'Calories': '18', 'Vitamin C': '13.7mg', 'Lycopene': 'High'},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'onion',
        name: 'Red Onion',
        description: 'Fresh red onions, essential for cooking. Strong flavor and aroma.',
        price: 30.0,
        imageUrl: 'https://images.unsplash.com/photo-1508313880080-c4bef43d2e91?w=400&h=400&fit=crop',
        imageUrls: ['https://images.unsplash.com/photo-1508313880080-c4bef43d2e91?w=400&h=400&fit=crop'],
        categoryId: 'vegetables',
        categoryName: 'Vegetables',
        unit: 'kg',
        quantity: 1.0,
        stockQuantity: 35,
        isAvailable: true,
        isFeatured: false,
        rating: 4.0,
        reviewCount: 12,
        tags: ['onion', 'vegetable', 'cooking', 'spice'],
        nutritionInfo: {'Calories': '40', 'Fiber': '1.7g', 'Vitamin C': '7.4mg'},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      
      // Dairy
      ProductModel(
        id: 'milk-1l',
        name: 'Fresh Milk',
        description: 'Pure fresh milk, rich in calcium and protein. Perfect for daily consumption.',
        price: 55.0,
        imageUrl: 'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400&h=400&fit=crop',
        imageUrls: ['https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400&h=400&fit=crop'],
        categoryId: 'dairy',
        categoryName: 'Dairy',
        unit: 'liter',
        quantity: 1.0,
        stockQuantity: 20,
        isAvailable: true,
        isFeatured: true,
        rating: 4.6,
        reviewCount: 45,
        tags: ['milk', 'dairy', 'calcium', 'protein'],
        nutritionInfo: {'Calories': '42', 'Protein': '3.4g', 'Calcium': '113mg'},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      
      // Bakery
      ProductModel(
        id: 'bread-white',
        name: 'White Bread',
        description: 'Soft and fresh white bread, perfect for sandwiches and toast.',
        price: 35.0,
        discountPrice: 30.0,
        imageUrl: 'https://images.unsplash.com/photo-1549931319-a545dcf3bc73?w=400&h=400&fit=crop',
        imageUrls: ['https://images.unsplash.com/photo-1549931319-a545dcf3bc73?w=400&h=400&fit=crop'],
        categoryId: 'bakery',
        categoryName: 'Bakery',
        unit: 'piece',
        quantity: 1.0,
        stockQuantity: 15,
        isAvailable: true,
        isFeatured: false,
        rating: 4.1,
        reviewCount: 8,
        tags: ['bread', 'bakery', 'sandwich', 'breakfast'],
        nutritionInfo: {'Calories': '265', 'Carbs': '49g', 'Protein': '9g'},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // Snacks & Beverages
      ProductModel(
        id: 'chips-plain',
        name: 'Potato Chips',
        description: 'Classic salted potato chips. Crispy and delicious.',
        price: 20.0,
        imageUrl: 'https://images.unsplash.com/photo-1599597434984-8d5f8d9abb47?w=400&h=400&fit=crop',
        imageUrls: [],
        categoryId: 'snacks_beverages',
        categoryName: 'Snacks & Beverages',
        unit: 'packet',
        quantity: 1.0,
        stockQuantity: 100,
        isAvailable: true,
        isFeatured: false,
        rating: 4.0,
        reviewCount: 10,
        tags: ['chips','snacks'],
        nutritionInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'cola-750ml',
        name: 'Cold Drink 750ml',
        description: 'Chilled carbonated beverage.',
        price: 45.0,
        imageUrl: 'https://images.unsplash.com/photo-1596803244618-8b4d63ea36f4?w=400&h=400&fit=crop',
        imageUrls: [],
        categoryId: 'snacks_beverages',
        categoryName: 'Snacks & Beverages',
        unit: 'bottle',
        quantity: 0.75,
        stockQuantity: 60,
        isAvailable: true,
        isFeatured: false,
        rating: 4.1,
        reviewCount: 14,
        tags: ['drink','beverage'],
        nutritionInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // Personal Care & Hygiene
      ProductModel(
        id: 'soap-4pack',
        name: 'Bath Soap (Pack of 4)',
        description: 'Gentle bathing soap with pleasant fragrance.',
        price: 120.0,
        imageUrl: 'https://images.unsplash.com/photo-1587019158091-1a10f44d7a5a?w=400&h=400&fit=crop',
        imageUrls: [],
        categoryId: 'personal_care',
        categoryName: 'Personal Care & Hygiene',
        unit: 'pack',
        quantity: 4.0,
        stockQuantity: 90,
        isAvailable: true,
        isFeatured: false,
        rating: 4.2,
        reviewCount: 20,
        tags: ['soap','personal care'],
        nutritionInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'toothpaste-200g',
        name: 'Toothpaste (200g)',
        description: 'Fluoride toothpaste for complete oral care.',
        price: 95.0,
        imageUrl: 'https://images.unsplash.com/photo-1622206315477-4e6903a2aca0?w=400&h=400&fit=crop',
        imageUrls: [],
        categoryId: 'personal_care',
        categoryName: 'Personal Care & Hygiene',
        unit: 'tube',
        quantity: 0.2,
        stockQuantity: 120,
        isAvailable: true,
        isFeatured: false,
        rating: 4.3,
        reviewCount: 25,
        tags: ['toothpaste','hygiene'],
        nutritionInfo: {},
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    for (var product in products) {
      await ProductService.addProduct(product);
    }
    
    print('🛒 Added ${products.length} products');
  }
}
