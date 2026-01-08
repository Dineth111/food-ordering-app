import 'package:dartz/dartz.dart';
import 'package:food_ordering_app/core/errors/exceptions.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/data/datasources/favorite_local_datasource.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';
import 'package:food_ordering_app/domain/repositories/favorite_repository.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteLocalDataSource localDataSource;

  FavoriteRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, void>> addFavoriteFoodItem(FoodItem foodItem) async {
    try {
      await localDataSource.addFavoriteFoodItem(foodItem);
      return const Right(null);
    } on CacheException {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<FoodItem>>> getFavoriteFoodItems() async {
    try {
      final favoriteItems = await localDataSource.getFavoriteFoodItems();
      return Right(favoriteItems);
    } on CacheException {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> isFavoriteFoodItem(String foodItemId) async {
    try {
      final isFavorite = await localDataSource.isFavoriteFoodItem(foodItemId);
      return Right(isFavorite);
    } on CacheException {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> removeFavoriteFoodItem(
      String foodItemId) async {
    try {
      await localDataSource.removeFavoriteFoodItem(foodItemId);
      return const Right(null);
    } on CacheException {
      return Left(CacheFailure());
    }
  }
}
