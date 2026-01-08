import 'package:dartz/dartz.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/domain/entities/order_entity.dart';

abstract class OrderRepository {
  Future<Either<Failure, List<OrderEntity>>> getOrderHistory(String userId);
}

