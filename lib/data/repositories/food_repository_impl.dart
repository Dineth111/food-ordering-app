import 'package:dartz/dartz.dart';
import 'package:food_ordering_app/core/errors/exceptions.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/data/datasources/food_local_datasource.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';
import 'package:food_ordering_app/domain/repositories/food_repository.dart';

class FoodRepositoryImpl implements FoodRepository {
  final FoodLocalDataSource localDataSource;

  FoodRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<FoodItem>>> getFoodItems({String? query, String? category}) async {
    try {
      final foodItems = await localDataSource.getFoodItems(query: query, category: category);
      return Right(foodItems);
    } on CacheException {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<String>>> getFoodCategories() async {
    try {
      final categories = await localDataSource.getFoodCategories();
      return Right(categories);
    } on CacheException {
      return Left(CacheFailure());
    }
  }
}

