import 'package:dartz/dartz.dart';
import 'package:food_ordering_app/core/errors/exceptions.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/data/datasources/order_local_datasource.dart';
import 'package:food_ordering_app/domain/entities/order_entity.dart';
import 'package:food_ordering_app/domain/repositories/order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderLocalDataSource localDataSource;

  OrderRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<OrderEntity>>> getOrderHistory(String userId) async {
    try {
      final orderHistory = await localDataSource.getOrderHistory(userId);
      return Right(orderHistory);
    } on CacheException {
      return Left(CacheFailure());
    }
  }
}

