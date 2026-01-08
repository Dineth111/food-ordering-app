import 'package:equatable/equatable.dart';
import 'package:food_ordering_app/domain/entities/cart_item.dart';

class OrderEntity extends Equatable {
  final String id;
  final DateTime orderDate;
  final double totalAmount;
  final List<CartItem> items;

  const OrderEntity({
    required this.id,
    required this.orderDate,
    required this.totalAmount,
    required this.items,
  });

  @override
  List<Object?> get props => [id, orderDate, totalAmount, items];
}

