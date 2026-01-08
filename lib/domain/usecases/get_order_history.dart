import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/core/usecases/usecase.dart';
import 'package:food_ordering_app/domain/entities/order_entity.dart';
import 'package:food_ordering_app/domain/repositories/order_repository.dart';

class GetOrderHistory implements UseCase<List<OrderEntity>, GetOrderHistoryParams> {
  final OrderRepository repository;

  GetOrderHistory(this.repository);

  @override
  Future<Either<Failure, List<OrderEntity>>> call(GetOrderHistoryParams params) async {
    return await repository.getOrderHistory(params.userId);
  }
}

class GetOrderHistoryParams extends Equatable {
  final String userId;

  const GetOrderHistoryParams({required this.userId});

  @override
  List<Object?> get props => [userId];
}

