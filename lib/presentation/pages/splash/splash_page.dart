import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:food_ordering_app/core/constants/app_constants.dart';
import 'package:food_ordering_app/presentation/theme/app_colors.dart';
import 'package:food_ordering_app/presentation/theme/app_typography.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  _navigateToNextScreen() async {
    await Future.delayed(AppConstants.splashDuration, () {});
    if (mounted) {
      GoRouter.of(context).go('/welcome'); // Navigate to Welcome Screen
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
            Image.asset(
              'assets/images/food1.webp',
              height: 200, // Adjust size as needed
            ),
            const SizedBox(height: 24),
            Text(
              AppConstants.appName,
              style:
                  AppTypography.headlineLarge.copyWith(color: AppColors.white),
            ),
          ],
        ),
      ),
    );
  }
}
