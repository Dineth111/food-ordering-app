import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/data/datasources/order_local_datasource.dart';
import 'package:food_ordering_app/data/datasources/order_local_datasource_impl.dart';
import 'package:food_ordering_app/data/repositories/order_repository_impl.dart';
import 'package:food_ordering_app/domain/entities/order_entity.dart';
import 'package:food_ordering_app/domain/repositories/order_repository.dart';
import 'package:food_ordering_app/domain/usecases/get_order_history.dart';

// Dependency Injection
final orderLocalDataSourceProvider = Provider<OrderLocalDataSource>((ref) {
  return OrderLocalDataSourceImpl();
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepositoryImpl(
      localDataSource: ref.watch(orderLocalDataSourceProvider));
});

final getOrderHistoryUseCaseProvider = Provider<GetOrderHistory>((ref) {
  return GetOrderHistory(ref.watch(orderRepositoryProvider));
});

// Order History State Management
class OrderHistoryState {
  final List<OrderEntity> orders;
  final bool isLoading;
  final Failure? error;

  OrderHistoryState(
      {this.orders = const [], this.isLoading = false, this.error});

  OrderHistoryState copyWith({
    List<OrderEntity>? orders,
    bool? isLoading,
    Failure? error,
  }) {
    return OrderHistoryState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class OrderHistoryNotifier extends StateNotifier<OrderHistoryState> {
  final GetOrderHistory _getOrderHistory;

  OrderHistoryNotifier(this._getOrderHistory) : super(OrderHistoryState());

  Future<void> fetchOrderHistory(String userId) async {
    state = state.copyWith(isLoading: true, error: null);
    final result =
        await _getOrderHistory(GetOrderHistoryParams(userId: userId));
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (orders) => state.copyWith(isLoading: false, orders: orders),
    );
  }
}

final orderHistoryProvider =
    StateNotifierProvider<OrderHistoryNotifier, OrderHistoryState>((ref) {
  return OrderHistoryNotifier(
    ref.watch(getOrderHistoryUseCaseProvider),
  );
});
