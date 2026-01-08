import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_ordering_app/presentation/providers/favorite_provider.dart';
import 'package:food_ordering_app/presentation/theme/app_colors.dart';
import 'package:food_ordering_app/presentation/theme/app_typography.dart';
import 'package:food_ordering_app/presentation/widgets/bottom_nav_bar.dart';
import 'package:food_ordering_app/presentation/widgets/food_card.dart'; // Import FoodCard
import 'package:food_ordering_app/presentation/providers/cart_provider.dart'; // Import CartProvider

class FavoritePage extends ConsumerWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteState = ref.watch(favoriteProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
      ),
      body: favoriteState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : favoriteState.favoriteItems.isEmpty
              ? Center(
                  child: Text(
                    'You have no favorite items yet.',
                    style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16.0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                    childAspectRatio: 0.75, // Adjust as needed to fit content
                  ),
                  itemCount: favoriteState.favoriteItems.length,
                  itemBuilder: (context, index) {
                    final foodItem = favoriteState.favoriteItems[index];
                    return FoodCard(
                      foodItem: foodItem,
                      onAddToCart: () {
                        ref.read(cartProvider.notifier).addItem(foodItem, 1);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added ${foodItem.name} to cart!')),
                        );
                      },
                    );
                  },
                ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
    );
  }
}
