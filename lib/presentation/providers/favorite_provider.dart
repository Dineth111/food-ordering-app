import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_ordering_app/core/errors/failures.dart';
import 'package:food_ordering_app/core/usecases/usecase.dart';
import 'package:food_ordering_app/data/datasources/favorite_local_datasource.dart';
import 'package:food_ordering_app/data/datasources/favorite_local_datasource_impl.dart';
import 'package:food_ordering_app/data/repositories/favorite_repository_impl.dart';
import 'package:food_ordering_app/domain/entities/food_item.dart';
import 'package:food_ordering_app/domain/repositories/favorite_repository.dart';
import 'package:food_ordering_app/domain/usecases/favorite_usecases.dart';

// Dependency Injection
final favoriteLocalDataSourceProvider = Provider<FavoriteLocalDataSource>((ref) {
  return FavoriteLocalDataSourceImpl();
});

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  return FavoriteRepositoryImpl(localDataSource: ref.watch(favoriteLocalDataSourceProvider));
});

final getFavoriteFoodItemsUseCaseProvider = Provider<GetFavoriteFoodItems>((ref) {
  return GetFavoriteFoodItems(ref.watch(favoriteRepositoryProvider));
});

final addFavoriteFoodItemUseCaseProvider = Provider<AddFavoriteFoodItem>((ref) {
  return AddFavoriteFoodItem(ref.watch(favoriteRepositoryProvider));
});

final removeFavoriteFoodItemUseCaseProvider = Provider<RemoveFavoriteFoodItem>((ref) {
  return RemoveFavoriteFoodItem(ref.watch(favoriteRepositoryProvider));
});

final isFavoriteFoodItemUseCaseProvider = Provider<IsFavoriteFoodItem>((ref) {
  return IsFavoriteFoodItem(ref.watch(favoriteRepositoryProvider));
});

// Favorite State Management
class FavoriteState {
  final List<FoodItem> favoriteItems;
  final bool isLoading;
  final Failure? error;

  FavoriteState({this.favoriteItems = const [], this.isLoading = false, this.error});

  FavoriteState copyWith({
    List<FoodItem>? favoriteItems,
    bool? isLoading,
    Failure? error,
  }) {
    return FavoriteState(
      favoriteItems: favoriteItems ?? this.favoriteItems,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class FavoriteNotifier extends StateNotifier<FavoriteState> {
  final GetFavoriteFoodItems _getFavoriteFoodItems;
  final AddFavoriteFoodItem _addFavoriteFoodItem;
  final RemoveFavoriteFoodItem _removeFavoriteFoodItem;
  final IsFavoriteFoodItem _isFavoriteFoodItem;

  FavoriteNotifier(
    this._getFavoriteFoodItems,
    this._addFavoriteFoodItem,
    this._removeFavoriteFoodItem,
    this._isFavoriteFoodItem,
  ) : super(FavoriteState()) {
    loadFavoriteItems();
  }

  Future<void> loadFavoriteItems() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _getFavoriteFoodItems(NoParams());
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (items) => state.copyWith(isLoading: false, favoriteItems: items),
    );
  }

  Future<void> addFavorite(FoodItem foodItem) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _addFavoriteFoodItem(AddFavoriteParams(foodItem: foodItem));
    state = await result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (_) async => state.copyWith(isLoading: false, favoriteItems: [...state.favoriteItems, foodItem]),
    );
  }

  Future<void> removeFavorite(String foodItemId) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _removeFavoriteFoodItem(RemoveFavoriteParams(foodItemId: foodItemId));
    state = await result.fold(
      (failure) => state.copyWith(isLoading: false, error: failure),
      (_) async => state.copyWith(
        isLoading: false,
        favoriteItems: state.favoriteItems.where((item) => item.id != foodItemId).toList(),
      ),
    );
  }

  Future<bool> checkIsFavorite(String foodItemId) async {
    final result = await _isFavoriteFoodItem(IsFavoriteParams(foodItemId: foodItemId));
    return result.fold(
      (failure) => false,
      (isFavorite) => isFavorite,
    );
  }
}

final favoriteProvider = StateNotifierProvider<FavoriteNotifier, FavoriteState>((ref) {
  return FavoriteNotifier(
    ref.watch(getFavoriteFoodItemsUseCaseProvider),
    ref.watch(addFavoriteFoodItemUseCaseProvider),
    ref.watch(removeFavoriteFoodItemUseCaseProvider),
    ref.watch(isFavoriteFoodItemUseCaseProvider),
  );
});

