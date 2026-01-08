import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_ordering_app/presentation/theme/app_colors.dart';
import 'package:food_ordering_app/presentation/theme/app_typography.dart';
import 'package:food_ordering_app/presentation/widgets/bottom_nav_bar.dart';
import 'package:food_ordering_app/services/notification_service.dart'; // Import NotificationService
import 'package:food_ordering_app/presentation/providers/notification_provider.dart';
import 'package:food_ordering_app/presentation/providers/settings_provider.dart';

class PaymentSuccessPage extends ConsumerStatefulWidget {
  // Changed to ConsumerStatefulWidget
  const PaymentSuccessPage({super.key});

  @override
  ConsumerState<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends ConsumerState<PaymentSuccessPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_showOrderConfirmationNotification);
  }

  void _showOrderConfirmationNotification() {
    ref.read(notificationProvider.notifier).addNotification(
          title: 'Order Confirmed!',
          body: 'Your order has been placed and is being prepared.',
          payload: 'order_details',
        );

    final enabled =
        ref.read(settingsProvider).valueOrNull?.notificationsEnabled ?? true;
    if (enabled) {
      NotificationService.instance.showOrderConfirmed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: AppColors.white,
              size: 100,
            ),
            const SizedBox(height: 24),
            Text(
              'Payment Successful!',
              style:
                  AppTypography.headlineMedium.copyWith(color: AppColors.white),
            ),
            const SizedBox(height: 16),
            Text(
              'Your order has been placed and will be delivered soon.',
              style: AppTypography.bodyLarge
                  .copyWith(color: AppColors.white.withAlpha(204)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () {
                GoRouter.of(context).go('/home'); // Navigate back to home
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Back to Home',
                style:
                    AppTypography.labelLarge.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar:
          const BottomNavBar(currentIndex: 0), // Navigate to Home after success
    );
  }
}
