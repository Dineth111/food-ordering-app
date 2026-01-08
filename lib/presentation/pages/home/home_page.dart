import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';
import 'package:food_ordering_app/presentation/theme/app_colors.dart';
import 'package:food_ordering_app/presentation/theme/app_typography.dart';
import 'package:food_ordering_app/presentation/widgets/food_card.dart';
import 'package:food_ordering_app/presentation/providers/cart_provider.dart';
import 'package:food_ordering_app/presentation/widgets/bottom_nav_bar.dart';
import 'package:food_ordering_app/presentation/providers/food_provider.dart'; // Import FoodProvider
import 'package:food_ordering_app/presentation/providers/user_profile_provider.dart';
import 'package:food_ordering_app/presentation/providers/auth_provider.dart';
import 'package:food_ordering_app/presentation/providers/notification_provider.dart';
import 'package:food_ordering_app/presentation/providers/profile_photo_provider.dart';
import 'package:food_ordering_app/utils/local_file_image.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load food items and categories when the page initializes
    Future.microtask(() {
      ref.read(foodProvider.notifier).fetchFoodItems();
      ref.read(foodProvider.notifier).fetchFoodCategories();
      ref.read(userProfileProvider.notifier).loadUserProfile('1');
    });
    _searchController.addListener(() {
      ref.read(foodProvider.notifier).setSearchQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final foodState = ref.watch(foodProvider);
    final userProfileState = ref.watch(userProfileProvider);
    final photoPath = ref.watch(profilePhotoProvider).valueOrNull;
    final notificationsAsync = ref.watch(notificationProvider);
    final notifications = notificationsAsync.valueOrNull ?? const [];
    final unreadCount = ref.watch(notificationProvider.notifier).unreadCount;

    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: AppColors.primary),
                child: Row(
                  children: [
                    ClipOval(
                      child: _DrawerAvatar(photoPath: photoPath),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userProfileState.user?.name ?? 'User',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleLarge
                                .copyWith(color: AppColors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            userProfileState.user?.email ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home),
                title: const Text('Home'),
                onTap: () {
                  Navigator.of(context).pop();
                  GoRouter.of(context).go('/home');
                },
              ),
              ListTile(
                leading: const Icon(Icons.favorite_border),
                title: const Text('Favorites'),
                onTap: () {
                  Navigator.of(context).pop();
                  GoRouter.of(context).go('/favorite');
                },
              ),
              ListTile(
                leading: const Icon(Icons.shopping_cart_outlined),
                title: const Text('Cart'),
                onTap: () {
                  Navigator.of(context).pop();
                  GoRouter.of(context).go('/cart');
                },
              ),
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Order History'),
                onTap: () {
                  Navigator.of(context).pop();
                  GoRouter.of(context).push('/order-history');
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Profile'),
                onTap: () {
                  Navigator.of(context).pop();
                  GoRouter.of(context).go('/profile');
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.error),
                title: const Text('Logout'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) {
                    GoRouter.of(context).go('/login');
                  }
                },
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: Row(
          children: [
            const Icon(Icons.location_on),
            const SizedBox(width: 8),
            Text(
              'Work place', // Placeholder for location
              style: AppTypography.titleLarge.copyWith(color: AppColors.white),
            ),
            const Icon(Icons.keyboard_arrow_down),
          ],
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none),
                onPressed: () {
                  GoRouter.of(context).push('/notifications');
                },
              ),
              if (unreadCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : unreadCount.toString(),
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search bar (moved inside the body for better integration with filters)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for food...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppColors.lightGrey.withAlpha(128),
              ),
            ),
          ),
          // Category Icons Row
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: SizedBox(
              height: 100, // Height for the category row
              child: foodState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: foodState.categories.length,
                      itemBuilder: (context, index) {
                        final category = foodState.categories[index];
                        bool isSelected =
                            (foodState.selectedCategory == category);
                        return GestureDetector(
                          onTap: () {
                            ref
                                .read(foodProvider.notifier)
                                .setSelectedCategory(category);
                          },
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.lightGrey.withAlpha(128),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: AnimatedScale(
                                    scale: isSelected ? 1.2 : 1.0,
                                    duration: const Duration(milliseconds: 200),
                                    child: Icon(_getCategoryIcon(category),
                                        color: isSelected
                                            ? AppColors.white
                                            : AppColors.textPrimary),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(category,
                                    style: AppTypography.labelMedium.copyWith(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.textSecondary)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                const Text('Notifications', style: AppTypography.titleMedium),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    GoRouter.of(context).push('/notifications');
                  },
                  child: const Text('View all'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: notificationsAsync.isLoading
                  ? const ListTile(
                      leading: Icon(
                        Icons.notifications,
                        color: AppColors.primary,
                      ),
                      title: Text('Loading notifications…',
                          style: AppTypography.titleMedium),
                    )
                  : notifications.isEmpty
                      ? const ListTile(
                          leading: Icon(
                            Icons.notifications_none,
                            color: AppColors.primary,
                          ),
                          title: Text(
                            'No notifications yet',
                            style: AppTypography.titleMedium,
                          ),
                          subtitle: Text(
                            'Order updates and alerts will appear here.',
                            style: AppTypography.bodySmall,
                          ),
                        )
                      : ListTile(
                          leading: const Icon(
                            Icons.notifications,
                            color: AppColors.primary,
                          ),
                          title: Text(
                            notifications.first.title,
                            style: AppTypography.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            notifications.first.body,
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.textSecondary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            GoRouter.of(context).push('/notifications');
                          },
                        ),
            ),
          ),
          // Food Items GridView
          Expanded(
            child: foodState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : foodState.foodItems.isEmpty
                    ? Center(
                        child: Text(
                          'No food items found.',
                          style: AppTypography.titleMedium
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16.0),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16.0,
                          mainAxisSpacing: 16.0,
                          childAspectRatio:
                              0.75, // Adjust as needed to fit content
                        ),
                        itemCount: foodState.foodItems.length,
                        itemBuilder: (context, index) {
                          final foodItem = foodState.foodItems[index];
                          return FoodCard(
                            foodItem: foodItem,
                            onAddToCart: () {
                              ref
                                  .read(cartProvider.notifier)
                                  .addItem(foodItem, 1);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Added ${foodItem.name} to cart!')),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'All':
        return Icons.category;
      case 'Salad':
        return Icons.eco;
      case 'Burger':
        return Icons.lunch_dining;
      case 'Pizza':
        return Icons.local_pizza;
      case 'Pasta':
        return Icons.dinner_dining;
      case 'Sushi':
        return Icons.set_meal;
      case 'Biriyani':
        return Icons.rice_bowl;
      default:
        return Icons.fastfood;
    }
  }
}

// Custom Search Delegate for food items
class FoodSearchDelegate extends SearchDelegate {
  final WidgetRef ref;
  final List<FoodItem> foodItems;

  FoodSearchDelegate(this.ref, this.foodItems);

  @override
  String get searchFieldLabel => 'Search for food...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final filteredItems = foodItems
        .where((item) => item.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16.0,
        mainAxisSpacing: 16.0,
        childAspectRatio: 0.75,
      ),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final foodItem = filteredItems[index];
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
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestionList = query.isEmpty
        ? foodItems
        : foodItems
            .where(
                (item) => item.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
    return ListView.builder(
      itemCount: suggestionList.length,
      itemBuilder: (context, index) {
        final foodItem = suggestionList[index];
        return ListTile(
          leading: Image.asset(
            foodItem.imageUrl,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 50,
                height: 50,
                color: AppColors.lightGrey,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              );
            },
          ),
          title: Text(foodItem.name),
          onTap: () {
            query = foodItem.name;
            showResults(context);
          },
        );
      },
    );
  }
}

class _DrawerAvatar extends StatelessWidget {
  final String? photoPath;

  const _DrawerAvatar({required this.photoPath});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 56,
      height: 56,
      color: AppColors.white.withAlpha(51),
      alignment: Alignment.center,
      child: const Icon(Icons.person, color: AppColors.white),
    );

    final path = photoPath;
    if (path == null || path.isEmpty) return fallback;

    return localFileImage(
      path: path,
      width: 56,
      height: 56,
      fit: BoxFit.cover,
      fallback: fallback,
    );
  }
}
