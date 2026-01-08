import 'package:food_ordering_app/domain/entities/food_item.dart';

class CartItem {
  final FoodItem foodItem;
  final int quantity;

  const CartItem({
    required this.foodItem,
    required this.quantity,
  });

  String get id => foodItem.id;
  String get name => foodItem.name;
  String get description => foodItem.description;
  double get price => foodItem.price;
  String get imageUrl => foodItem.imageUrl;
  bool get isFavorite => foodItem.isFavorite;
  double? get discount => foodItem.discount;

  CartItem copyWith({
    FoodItem? foodItem,
    int? quantity,
  }) {
    return CartItem(
      foodItem: foodItem ?? this.foodItem,
      quantity: quantity ?? this.quantity,
    );
  }
}
