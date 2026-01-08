import 'package:go_router/go_router.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart'; // Import FoodItem
import 'package:food_ordering_app/presentation/pages/splash/splash_page.dart';
import 'package:food_ordering_app/presentation/pages/welcome/welcome_page.dart';
import 'package:food_ordering_app/presentation/pages/auth/login_page.dart';
import 'package:food_ordering_app/presentation/pages/auth/register_page.dart';
import 'package:food_ordering_app/presentation/pages/home/home_page.dart';
import 'package:food_ordering_app/presentation/pages/food_details/food_details_page.dart'; // Import FoodDetailsPage
import 'package:food_ordering_app/presentation/pages/cart/cart_page.dart'; // Import CartPage
import 'package:food_ordering_app/presentation/pages/favorite/favorite_page.dart'; // Import FavoritePage
import 'package:food_ordering_app/presentation/pages/profile/profile_page.dart'; // Import ProfilePage
import 'package:food_ordering_app/presentation/pages/checkout/checkout_page.dart'; // Import CheckoutPage
import 'package:food_ordering_app/presentation/pages/checkout/payment_success_page.dart'; // Import PaymentSuccessPage
import 'package:food_ordering_app/presentation/pages/address/address_page.dart'; // Import AddressPage
import 'package:food_ordering_app/presentation/pages/order_history/order_history_page.dart'; // Import OrderHistoryPage
import 'package:food_ordering_app/presentation/pages/notifications/notifications_page.dart';
import 'package:food_ordering_app/presentation/widgets/custom_page_transition.dart'; // Import Custom Transitions

final GoRouter appRouter = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => CustomFadeTransition(
        key: state.pageKey,
        child: const SplashPage(),
      ),
    ),
    GoRoute(
      path: '/splash',
      pageBuilder: (context, state) => CustomFadeTransition(
        key: state.pageKey,
        child: const SplashPage(),
      ),
    ),
    GoRoute(
      path: '/welcome',
      pageBuilder: (context, state) => CustomFadeTransition(
        key: state.pageKey,
        child: const WelcomePage(),
      ),
    ),
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) => CustomSlideTransition(
        key: state.pageKey,
        child: const LoginPage(),
      ),
    ),
    GoRoute(
      path: '/register',
      pageBuilder: (context, state) => CustomSlideTransition(
        key: state.pageKey,
        child: const RegisterPage(),
      ),
    ),
    GoRoute(
      path: '/home',
      pageBuilder: (context, state) => CustomFadeTransition(
        key: state.pageKey,
        child: const HomePage(),
      ),
    ),
    GoRoute(
      path: '/food-details',
      pageBuilder: (context, state) {
        final foodItem = state.extra as FoodItem;
        return CustomSlideTransition(
          key: state.pageKey,
          child: FoodDetailsPage(foodItem: foodItem),
        );
      },
    ),
    GoRoute(
      path: '/cart',
      pageBuilder: (context, state) => CustomFadeTransition(
        key: state.pageKey,
        child: const CartPage(),
      ),
    ),
    GoRoute(
      path: '/favorite',
      pageBuilder: (context, state) => CustomFadeTransition(
        key: state.pageKey,
        child: const FavoritePage(),
      ),
    ),
    GoRoute(
      path: '/profile',
      pageBuilder: (context, state) => CustomFadeTransition(
        key: state.pageKey,
        child: const ProfilePage(),
      ),
    ),
    GoRoute(
      path: '/checkout',
      pageBuilder: (context, state) => CustomSlideTransition(
        key: state.pageKey,
        child: const CheckoutPage(),
      ),
    ),
    GoRoute(
      path: '/payment-success',
      pageBuilder: (context, state) => CustomSlideTransition(
        key: state.pageKey,
        child: const PaymentSuccessPage(),
      ),
    ),
    GoRoute(
      path: '/address',
      pageBuilder: (context, state) => CustomSlideTransition(
        key: state.pageKey,
        child: const AddressPage(),
      ),
    ),
    GoRoute(
      path: '/order-history',
      pageBuilder: (context, state) => CustomSlideTransition(
        key: state.pageKey,
        child: const OrderHistoryPage(),
      ),
    ),
    GoRoute(
      path: '/notifications',
      pageBuilder: (context, state) => CustomSlideTransition(
        key: state.pageKey,
        child: const NotificationsPage(),
      ),
    ),
  ],
);
