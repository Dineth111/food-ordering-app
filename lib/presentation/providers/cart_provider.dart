import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_ordering_app/domain/entities/cart_item.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(FoodItem foodItem, int quantity) {
    final existingItemIndex =
        state.indexWhere((item) => item.id == foodItem.id);

    if (existingItemIndex != -1) {
      // Item already in cart, update quantity
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingItemIndex)
            state[i].copyWith(quantity: state[i].quantity + quantity)
          else
            state[i],
      ];
    } else {
      // Add new item to cart
      state = [
        ...state,
        CartItem(
          foodItem: foodItem,
          quantity: quantity,
        ),
      ];
    }
  }

  void removeItem(String foodItemId) {
    state = state.where((item) => item.id != foodItemId).toList();
  }

  void increaseQuantity(String foodItemId) {
    state = [
      for (final item in state)
        if (item.id == foodItemId)
          item.copyWith(quantity: item.quantity + 1)
        else
          item,
    ];
  }

  void decreaseQuantity(String foodItemId) {
    state = [
      for (final item in state)
        if (item.id == foodItemId && item.quantity > 1)
          item.copyWith(quantity: item.quantity - 1)
        else
          item,
    ];
  }

  void clearCart() {
    state = [];
  }

  double get totalPrice {
    return state.fold(
        0.0, (total, current) => total + (current.price * current.quantity));
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});
