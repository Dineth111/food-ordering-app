import 'package:food_ordering_app/domain/entities/order_entity.dart';
import 'package:food_ordering_app/core/errors/exceptions.dart';

abstract class OrderLocalDataSource {
  /// Throws a [CacheException] for all error codes.
  Future<List<OrderEntity>> getOrderHistory(String userId);
}

