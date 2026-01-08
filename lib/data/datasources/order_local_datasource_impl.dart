import 'package:food_ordering_app/data/datasources/order_local_datasource.dart';
import 'package:food_ordering_app/domain/entities/order_entity.dart';
import 'package:food_ordering_app/domain/entities/cart_item.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  // Simulated list of past orders
  static final List<OrderEntity> _dummyOrderHistory = [
    OrderEntity(
      id: 'ORD001',
      orderDate: DateTime(2023, 10, 26, 14, 30),
      totalAmount: 45.00,
      items: [
        CartItem(
          foodItem: FoodItem(
            id: '2',
            name: 'Berger',
            description: 'A juicy burger with fresh vegetables and cheese.',
            price: 30.00,
            imageUrl: 'assets/images/food2.webp',
          ),
          quantity: 1,
        ),
        CartItem(
          foodItem: FoodItem(
            id: '1',
            name: 'Veg salad',
            description: 'A fresh and healthy veg salad in minutes!',
            price: 10.00,
            imageUrl: 'assets/images/food1.webp',
          ),
          quantity: 1,
        ),
      ],
    ),
    OrderEntity(
      id: 'ORD002',
      orderDate: DateTime(2023, 10, 20, 19, 00),
      totalAmount: 18.25,
      items: [
        CartItem(
          foodItem: FoodItem(
            id: '6',
            name: 'Sushi Set',
            description: 'Assorted sushi rolls.',
            price: 18.25,
            imageUrl: 'assets/images/food2.webp',
          ),
          quantity: 1,
        ),
      ],
    ),
    OrderEntity(
      id: 'ORD003',
      orderDate: DateTime(2023, 10, 15, 12, 15),
      totalAmount: 30.00,
      items: [
        CartItem(
          foodItem: FoodItem(
            id: '4',
            name: 'Pizza',
            description: 'Classic Italian pizza.',
            price: 25.00,
            imageUrl: 'assets/images/food4.webp',
          ),
          quantity: 1,
        ),
        CartItem(
          foodItem: FoodItem(
            id: '5',
            name: 'Pasta Carbonara',
            description: 'Creamy pasta with bacon.',
            price: 13.75,
            imageUrl: 'assets/images/food1.webp',
          ),
          quantity: 1,
        ),
      ],
    ),
  ];

  // Simulate a delay for local data operations
  Future<void> _mockLocalCall() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<List<OrderEntity>> getOrderHistory(String userId) async {
    await _mockLocalCall();
    // For now, return all dummy orders regardless of userId
    // In a real app, this would filter orders by the given userId
    return List.from(_dummyOrderHistory);
  }
}
