import 'package:food_ordering_app/domain/entities/food_item.dart';
import 'package:food_ordering_app/core/errors/exceptions.dart';

abstract class FavoriteLocalDataSource {
  /// Throws a [CacheException] for all error codes.
  Future<List<FoodItem>> getFavoriteFoodItems();
  Future<void> addFavoriteFoodItem(FoodItem foodItem);
  Future<void> removeFavoriteFoodItem(String foodItemId);
  Future<bool> isFavoriteFoodItem(String foodItemId);
}

