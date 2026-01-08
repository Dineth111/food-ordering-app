import 'package:food_ordering_app/data/datasources/food_local_datasource.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';

class FoodLocalDataSourceImpl implements FoodLocalDataSource {
  // Dummy data for food items
  static final List<FoodItem> _dummyFoodItems = [
    FoodItem(
      id: '1',
      name: 'Veg salad',
      description:
          'A fresh and healthy veg salad in minutes! Made with crunchy cucumbers, juicy tomatoes, colorful bell peppers, and sweet corn, this salad is perfect for a light meal or a side dish. Drizzled with lemon juice and olive oil, it\'s both refreshing and nutritious. Try it today!',
      price: 10.00,
      imageUrl: 'assets/images/food1.webp',
      isFavorite: true,
      discount: 10,
    ),
    FoodItem(
      id: '2',
      name: 'Berger',
      description: 'A juicy burger with fresh vegetables and cheese.',
      price: 30.00,
      imageUrl: 'assets/images/food2.webp',
      discount: 5,
    ),
    FoodItem(
      id: '3',
      name: 'Chicken Biriyani',
      description:
          'Aromatic basmati rice cooked with tender chicken pieces and a blend of spices.',
      price: 15.00,
      imageUrl: 'assets/images/food3.webp',
      isFavorite: true,
    ),
    FoodItem(
      id: '4',
      name: 'Pizza',
      description:
          'Classic Italian pizza with a crispy crust, rich tomato sauce, and mozzarella cheese.',
      price: 25.00,
      imageUrl: 'assets/images/food4.webp',
    ),
    FoodItem(
      id: '5',
      name: 'Pasta Carbonara',
      description: 'Creamy pasta with bacon and parmesan cheese.',
      price: 13.75,
      imageUrl: 'assets/images/food1.webp',
    ),
    FoodItem(
      id: '6',
      name: 'Sushi Set',
      description: 'Assorted sushi rolls with soy sauce and ginger.',
      price: 18.25,
      imageUrl: 'assets/images/food2.webp',
    ),
  ];

  // Simulate a delay for local data operations
  Future<void> _mockLocalCall() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<List<FoodItem>> getFoodItems({String? query, String? category}) async {
    await _mockLocalCall();
    List<FoodItem> filteredItems = _dummyFoodItems;

    if (query != null && query.isNotEmpty) {
      filteredItems = filteredItems
          .where(
              (item) => item.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }

    if (category != null && category.isNotEmpty && category != 'All') {
      // For simplicity, let's assume categories are part of the name or description for now
      // In a real app, food items would have explicit category IDs
      filteredItems = filteredItems
          .where((item) =>
              item.name.toLowerCase().contains(category.toLowerCase()))
          .toList();
    }
    return List.from(filteredItems);
  }

  @override
  Future<List<String>> getFoodCategories() async {
    await _mockLocalCall();
    // In a real app, these would come from a backend or a predefined list.
    return ['All', 'Salad', 'Burger', 'Pizza', 'Pasta', 'Sushi', 'Biriyani'];
  }
}
