import 'package:dartz/dartz.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';

abstract class FoodRepository {
  Future<Either<Failure, List<FoodItem>>> getFoodItems({String? query, String? category});
  Future<Either<Failure, List<String>>> getFoodCategories();
}

