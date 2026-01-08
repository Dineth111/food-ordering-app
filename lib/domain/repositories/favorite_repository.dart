import 'package:dartz/dartz.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';

abstract class FavoriteRepository {
  Future<Either<Failure, List<FoodItem>>> getFavoriteFoodItems();
  Future<Either<Failure, void>> addFavoriteFoodItem(FoodItem foodItem);
  Future<Either<Failure, void>> removeFavoriteFoodItem(String foodItemId);
  Future<Either<Failure, bool>> isFavoriteFoodItem(String foodItemId);
}

