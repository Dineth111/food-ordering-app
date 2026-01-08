import 'package:food_ordering_app/domain/entities/food_item.dart';
import 'package:food_ordering_app/core/errors/exceptions.dart';

abstract class FoodLocalDataSource {
  /// Throws a [CacheException] for all error codes.
  Future<List<FoodItem>> getFoodItems({String? query, String? category});
  Future<List<String>> getFoodCategories();
}

