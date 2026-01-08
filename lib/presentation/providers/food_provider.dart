import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/core/usecases/usecase.dart';
import 'package:food_ordering_app/data/datasources/food_local_datasource.dart';
import 'package:food_ordering_app/data/datasources/food_local_datasource_impl.dart';
import 'package:food_ordering_app/data/repositories/food_repository_impl.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';
import 'package:food_ordering_app/domain/repositories/food_repository.dart';
import 'package:food_ordering_app/domain/usecases/food_usecases.dart';

// Dependency Injection
final foodLocalDataSourceProvider = Provider<FoodLocalDataSource>((ref) {
  return FoodLocalDataSourceImpl();
});

final foodRepositoryProvider = Provider<FoodRepository>((ref) {
  return FoodRepositoryImpl(localDataSource: ref.watch(foodLocalDataSourceProvider));
});

final getFoodItemsUseCaseProvider = Provider<GetFoodItems>((ref) {
  return GetFoodItems(ref.watch(foodRepositoryProvider));
});

final getFoodCategoriesUseCaseProvider = Provider<GetFoodCategories>((ref) {
  return GetFoodCategories(ref.watch(foodRepositoryProvider));
});

// Food State Management
class FoodState {
  final List<FoodItem> foodItems;
  final List<String> categories;
  final String? selectedCategory;
  final String? searchQuery;
  final bool isLoading;
  final Failure? error;

  FoodState({
    this.foodItems = const [],
    this.categories = const [],
    this.selectedCategory,
    this.searchQuery,
    this.isLoading = false,
    this.error,
  });

  FoodState copyWith({
    List<FoodItem>? foodItems,
    List<String>? categories,
    String? selectedCategory,
    String? searchQuery,
    bool? isLoading,
    Failure? error,
  }) {
    return FoodState(
      foodItems: foodItems ?? this.foodItems,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class FoodNotifier extends StateNotifier<FoodState> {
  final GetFoodItems _getFoodItems;
  final GetFoodCategories _getFoodCategories;

  FoodNotifier(this._getFoodItems, this._getFoodCategories) : super(FoodState()) {
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await fetchFoodCategories();
    await fetchFoodItems();
  }

  Future<void> fetchFoodItems({String? query, String? category}) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _getFoodItems(FoodParams(query: query, category: category));
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (items) => state.copyWith(isLoading: false, foodItems: items),
    );
  }

  Future<void> fetchFoodCategories() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _getFoodCategories(NoParams());
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (categories) => state.copyWith(isLoading: false, categories: categories),
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    fetchFoodItems(query: query, category: state.selectedCategory);
  }

  void setSelectedCategory(String category) {
    state = state.copyWith(selectedCategory: category);
    fetchFoodItems(query: state.searchQuery, category: category);
  }
}

final foodProvider = StateNotifierProvider<FoodNotifier, FoodState>((ref) {
  return FoodNotifier(
    ref.watch(getFoodItemsUseCaseProvider),
    ref.watch(getFoodCategoriesUseCaseProvider),
  );
});

