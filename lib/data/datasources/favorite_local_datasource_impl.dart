import 'package:food_ordering_app/core/errors/exceptions.dart';
import 'package:food_ordering_app/data/datasources/favorite_local_datasource.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';

class FavoriteLocalDataSourceImpl implements FavoriteLocalDataSource {
  final List<FoodItem> _favoriteFoodItems = [];

  // Simulate a delay for local data operations
  Future<void> _mockLocalCall() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<void> addFavoriteFoodItem(FoodItem foodItem) async {
    await _mockLocalCall();
    if (!_favoriteFoodItems.any((item) => item.id == foodItem.id)) {
      _favoriteFoodItems.add(foodItem);
    } else {
      throw CacheException(); // Item already in favorites
    }
  }

  @override
  Future<List<FoodItem>> getFavoriteFoodItems() async {
    await _mockLocalCall();
    return List.from(_favoriteFoodItems); // Return a copy to prevent external modification
  }

  @override
  Future<bool> isFavoriteFoodItem(String foodItemId) async {
    await _mockLocalCall();
    return _favoriteFoodItems.any((item) => item.id == foodItemId);
  }

  @override
  Future<void> removeFavoriteFoodItem(String foodItemId) async {
    await _mockLocalCall();
    _favoriteFoodItems.removeWhere((item) => item.id == foodItemId);
  }
}

