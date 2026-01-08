import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/core/usecases/usecase.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';
import 'package:food_ordering_app/domain/repositories/favorite_repository.dart';

class GetFavoriteFoodItems implements UseCase<List<FoodItem>, NoParams> {
  final FavoriteRepository repository;

  GetFavoriteFoodItems(this.repository);

  @override
  Future<Either<Failure, List<FoodItem>>> call(NoParams params) async {
    return await repository.getFavoriteFoodItems();
  }
}

class AddFavoriteFoodItem implements UseCase<void, AddFavoriteParams> {
  final FavoriteRepository repository;

  AddFavoriteFoodItem(this.repository);

  @override
  Future<Either<Failure, void>> call(AddFavoriteParams params) async {
    return await repository.addFavoriteFoodItem(params.foodItem);
  }
}

class AddFavoriteParams extends Equatable {
  final FoodItem foodItem;

  const AddFavoriteParams({required this.foodItem});

  @override
  List<Object?> get props => [foodItem];
}

class RemoveFavoriteFoodItem implements UseCase<void, RemoveFavoriteParams> {
  final FavoriteRepository repository;

  RemoveFavoriteFoodItem(this.repository);

  @override
  Future<Either<Failure, void>> call(RemoveFavoriteParams params) async {
    return await repository.removeFavoriteFoodItem(params.foodItemId);
  }
}

class RemoveFavoriteParams extends Equatable {
  final String foodItemId;

  const RemoveFavoriteParams({required this.foodItemId});

  @override
  List<Object?> get props => [foodItemId];
}

class IsFavoriteFoodItem implements UseCase<bool, IsFavoriteParams> {
  final FavoriteRepository repository;

  IsFavoriteFoodItem(this.repository);

  @override
  Future<Either<Failure, bool>> call(IsFavoriteParams params) async {
    return repository.isFavoriteFoodItem(params.foodItemId);
  }
}

class IsFavoriteParams extends Equatable {
  final String foodItemId;

  const IsFavoriteParams({required this.foodItemId});

  @override
  List<Object?> get props => [foodItemId];
}
