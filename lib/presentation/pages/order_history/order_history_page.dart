import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'package:food_ordering_app/domain/entities/order_entity.dart';
import 'package:food_ordering_app/presentation/providers/order_history_provider.dart';
import 'package:food_ordering_app/presentation/theme/app_colors.dart';
import 'package:food_ordering_app/presentation/theme/app_typography.dart';
import 'package:food_ordering_app/presentation/widgets/bottom_nav_bar.dart'; // Assuming it might be used if accessed from main flow

class OrderHistoryPage extends ConsumerStatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  ConsumerState<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends ConsumerState<OrderHistoryPage> {
  @override
  void initState() {
    super.initState();
    // Assume a user ID is available, e.g., from an authenticated session
    Future.microtask(
        () => ref.read(orderHistoryProvider.notifier).fetchOrderHistory('1'));
  }

  @override
  Widget build(BuildContext context) {
    final orderHistoryState = ref.watch(orderHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
      ),
      body: orderHistoryState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : orderHistoryState.error != null
              ? Center(
                  child: Text(
                    'Error: ${orderHistoryState.error.runtimeType}',
                    style: AppTypography.titleMedium
                        .copyWith(color: AppColors.error),
                  ),
                )
              : orderHistoryState.orders.isEmpty
                  ? Center(
                      child: Text(
                        'You have no past orders.',
                        style: AppTypography.titleMedium
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: orderHistoryState.orders.length,
                      itemBuilder: (context, index) {
                        final order = orderHistoryState.orders[index];
                        return OrderCard(order: order);
                      },
                    ),
      bottomNavigationBar: const BottomNavBar(
          currentIndex: 3), // Assuming profile/order history is index 3
    );
  }
}

class OrderCard extends StatelessWidget {
  final OrderEntity order;

  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order ID: ${order.id}',
                  style: AppTypography.titleMedium,
                ),
                Text(
                  DateFormat('MMM dd, yyyy HH:mm').format(order.orderDate),
                  style: AppTypography.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
            const Divider(height: 24, thickness: 1),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: order.items.length,
              itemBuilder: (context, itemIndex) {
                final item = order.items[itemIndex];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.asset(
                          item.foodItem.imageUrl,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 40,
                              height: 40,
                              color: AppColors.lightGrey,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: AppColors.textSecondary,
                                size: 18,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${item.quantity} x ${item.foodItem.name}',
                          style: AppTypography.bodyLarge,
                        ),
                      ),
                      Text(
                        '\$${(item.quantity * item.foodItem.price).toStringAsFixed(2)}',
                        style: AppTypography.bodyLarge
                            .copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                );
              },
            ),
            const Divider(height: 24, thickness: 1),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total:',
                  style: AppTypography.titleLarge,
                ),
                Text(
                  '\$${order.totalAmount.toStringAsFixed(2)}',
                  style: AppTypography.headlineMedium
                      .copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}