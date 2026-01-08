import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';
import 'package:food_ordering_app/presentation/theme/app_colors.dart';
import 'package:food_ordering_app/presentation/theme/app_typography.dart';
import 'package:food_ordering_app/presentation/providers/cart_provider.dart';
import 'package:food_ordering_app/presentation/providers/favorite_provider.dart'; // Import FavoriteProvider

class FoodDetailsPage extends ConsumerStatefulWidget {
  final FoodItem foodItem;

  const FoodDetailsPage({super.key, required this.foodItem});

  @override
  ConsumerState<FoodDetailsPage> createState() => _FoodDetailsPageState();
}

class _FoodDetailsPageState extends ConsumerState<FoodDetailsPage> {
  int _quantity = 1;

  void _incrementQuantity() {
    setState(() {
      _quantity++;
    });
  }

  void _decrementQuantity() {
    setState(() {
      if (_quantity > 1) {
        _quantity--;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartNotifier = ref.read(cartProvider.notifier);
    final favoriteState = ref.watch(favoriteProvider);
    final isFavorite = favoriteState.favoriteItems
        .any((item) => item.id == widget.foodItem.id);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () {
            GoRouter.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? AppColors.accent : AppColors.textSecondary,
            ),
            onPressed: () {
              if (isFavorite) {
                ref
                    .read(favoriteProvider.notifier)
                    .removeFavorite(widget.foodItem.id);
              } else {
                ref
                    .read(favoriteProvider.notifier)
                    .addFavorite(widget.foodItem);
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: widget.foodItem.id,
                    child: Image.asset(
                      widget.foodItem.imageUrl,
                      width: double.infinity,
                      height: 300, // Increased height for better visual
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: double.infinity,
                          height: 300,
                          color: AppColors.lightGrey,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            color: AppColors.textSecondary,
                            size: 48,
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.foodItem.name,
                          style: AppTypography.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              '\$${(widget.foodItem.price * (1 - (widget.foodItem.discount ?? 0) / 100)).toStringAsFixed(2)}',
                              style: AppTypography.headlineLarge
                                  .copyWith(color: AppColors.primary),
                            ),
                            if (widget.foodItem.discount != null)
                              Padding(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: Text(
                                  '\$${widget.foodItem.price.toStringAsFixed(2)}',
                                  style: AppTypography.bodyLarge.copyWith(
                                    color: AppColors.textSecondary,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.foodItem.description,
                          style: AppTypography.bodyLarge
                              .copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Quantity',
                              style: AppTypography.titleMedium,
                            ),
                            Row(
                              children: [
                                FloatingActionButton.small(
                                  heroTag: 'decrement',
                                  onPressed: _decrementQuantity,
                                  backgroundColor: AppColors.lightGrey,
                                  child: const Icon(Icons.remove,
                                      color: AppColors.textPrimary),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: Text(
                                    '$_quantity',
                                    style: AppTypography.titleLarge,
                                  ),
                                ),
                                FloatingActionButton.small(
                                  heroTag: 'increment',
                                  onPressed: _incrementQuantity,
                                  backgroundColor: AppColors.primary,
                                  child: const Icon(Icons.add,
                                      color: AppColors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _buildDetailRow(Icons.location_on, 'Location', 'Kandy'),
                        const SizedBox(height: 16),
                        _buildDetailRow(Icons.delivery_dining, 'Delivery Time',
                            '30-35 min'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  cartNotifier.addItem(widget.foodItem, _quantity);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            'Added $_quantity x ${widget.foodItem.name} to cart!')),
                  );
                },
                icon: const Icon(Icons.shopping_cart),
                label: Text(
                    'Add to Cart (\$${(widget.foodItem.price * (1 - (widget.foodItem.discount ?? 0) / 100) * _quantity).toStringAsFixed(2)})'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: AppTypography.bodyLarge
                    .copyWith(color: AppColors.textSecondary)),
            Text(value, style: AppTypography.titleMedium),
          ],
        ),
      ],
    );
  }
}
