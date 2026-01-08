import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/core/usecases/usecase.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';
import 'package:food_ordering_app/domain/repositories/food_repository.dart';

class GetFoodItems implements UseCase<List<FoodItem>, FoodParams> {
  final FoodRepository repository;

  GetFoodItems(this.repository);

  @override
  Future<Either<Failure, List<FoodItem>>> call(FoodParams params) async {
    return await repository.getFoodItems(query: params.query, category: params.category);
  }
}

class FoodParams extends Equatable {
  final String? query;
  final String? category;

  const FoodParams({this.query, this.category});

  @override
  List<Object?> get props => [query, category];
}

class GetFoodCategories implements UseCase<List<String>, NoParams> {
  final FoodRepository repository;

  GetFoodCategories(this.repository);

  @override
  Future<Either<Failure, List<String>>> call(NoParams params) async {
    return await repository.getFoodCategories();
  }
}

